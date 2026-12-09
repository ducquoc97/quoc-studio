#!/usr/bin/env python3
"""Skill usage and user corrections across recent agent sessions, with no LLM.

Reads Claude Code transcripts (~/.claude/projects/*/*.jsonl) and Codex rollouts
(~/.codex/sessions/**/*.jsonl). A skill counts as used when a session calls the Skill
tool, runs its slash command, or reads its SKILL.md. Uses are counted by day, and only days inside the window count, so a long session does not bring in older days. A correction is a user message that
matches a category pattern right after an assistant turn in which skills were used.
Per-file results are cached, so a repeat run only reads new or changed files.

Usage: skill_usage.py [--days 7] [--corrections] [--top 8] [--json] [--no-cache]
"""
import argparse, calendar, collections, json, os, re, sys, time
from pathlib import Path

HOME = Path.home()
CACHE = HOME / '.cache/quoc-self-improve/index.json'
VERSION = 8
READ = re.compile(r'\b(?:cat|sed|head|tail|nl|bat|less|more|awk|read)\b[^|;&\n]*?/skills/([A-Za-z0-9_.-]+)/SKILL\.md')
CMD = re.compile(r'<command-name>/?([A-Za-z0-9_.:-]+)</command-name>')
CATS = {  # category -> pattern, matched on the lowercase user message
    'too long': r'nhiều chữ|dài quá|quá dài|rối|ít lại|ngắn|too long|verbose|shorter|too much text',
    'wrong': r'\bsai\b|không đúng|chưa đúng|\bwrong\b|incorrect|not right|that is not|không phải',
    'redo': r'(làm|sửa|update|check|thử|chạy) lại|\bredo\b|\bagain\b',
    'language': r'tiếng (anh|việt|nh)|english|vietnamese|\bvi\b ',
    'format': r'markdown|định dạng|\bformat|\bbảng\b|\btable\b|copy ra|slack',
    'path': r'abs path|đường dẫn|absolute path|path đâu|path đi',
    'missing': r'thiếu|missing|forgot|quên|còn gì|chưa có',
    'stop': r'\bđừng\b|\bdon.t\b|\bstop\b',
}
CATS = {k: re.compile(v) for k, v in CATS.items()}
SHELL_TOOLS = {'exec', 'shell', 'exec_command', 'local_shell', 'shell_command'}  # Codex tools that run commands
NOISE = ('<', '[Request interrupted', 'Caveat:', 'This session is being continued')


def installed():
    names = set()
    for root in (HOME / '.agents/skills', HOME / '.claude/skills', HOME / '.codex/skills'):
        if root.is_dir():
            names |= {p.name for p in root.iterdir() if (p / 'SKILL.md').exists()}
    return {n for n in names if not n.endswith(('.hm-backup', '.before-recovery'))}


def kind_of(first_line, src):
    if src == 'claude':
        return 'claude'
    try:
        origin = (json.loads(first_line).get('payload') or {}).get('source')
    except ValueError:
        origin = None
    return 'codex-sub' if isinstance(origin, dict) and 'subagent' in origin else 'codex'


def shell_text(pay):
    """The shell command of a Codex tool call, as plain text with real newlines."""
    raw = pay.get('arguments') or pay.get('input') or ''
    try:
        args = json.loads(raw) if isinstance(raw, str) else raw
    except ValueError:
        return str(raw)
    if isinstance(args, dict):
        cmd = args.get('cmd') or args.get('command') or ''
        return ' '.join(cmd) if isinstance(cmd, list) else str(cmd)
    return str(raw)


def user_text(d):
    """The human's text of a user record, or '' for tool results and injected context."""
    if d.get('isMeta'):  # Claude Code adds the skill text as a hidden user message
        return ''
    m = d.get('message') if isinstance(d.get('message'), dict) else {}
    pay = d.get('payload') if isinstance(d.get('payload'), dict) else {}
    if m.get('role') == 'user' and not d.get('isSidechain'):
        c = m.get('content')
        parts = [c] if isinstance(c, str) else [b.get('text', '') for b in c or [] if isinstance(b, dict) and b.get('type') == 'text']
    elif pay.get('type') == 'message' and pay.get('role') == 'user':
        parts = [b.get('text', '') for b in pay.get('content') or [] if isinstance(b, dict)]
    else:
        return ''
    text = ' '.join(p for p in parts if p and not p.lstrip().startswith(NOISE)).strip()
    if text.startswith('The user sent a new message while you were working'):
        text = text.split('\n', 1)[-1].strip()
    return '' if text.startswith('Read /') and 'worker.md' in text[:200] else text


def bump(store, skill, day):
    store.setdefault(skill, {})
    store[skill][day] = store[skill].get(day, 0) + 1


def scan(path, src, fday):
    res = {'kind': src, 'used': {}, 'cmds': {}, 'pr': False, 'turns': 0, 'corr': []}
    try:
        f = open(path, errors='replace')
    except OSError:
        return res
    with f:
        first = f.readline()
        res['kind'] = kind_of(first, src)
        recent = []  # skills used since the previous user message
        try:
            lines = [first] + list(f)
        except (OSError, UnicodeError):
            lines = [first]
        for line in lines:
            low = line.lower()
            hit_skill = 'skill' in low or 'gh pr create' in line
            is_user = '"role":"user"' in line or '"role": "user"' in line
            if not hit_skill and not is_user:
                continue
            try:
                d = json.loads(line)
            except ValueError:
                continue
            if not isinstance(d, dict):
                continue
            day = str(d.get('timestamp') or '')[:10] or fday
            txt = user_text(d)
            if txt:
                res['turns'] += 1
                lt = txt.lower()
                cats = [k for k, p in CATS.items() if p.search(lt)]
                if cats and recent and len(txt) < 600:
                    res['corr'].append({'cats': cats, 'skills': sorted(set(recent)), 'text': txt[:140], 'ts': d.get('timestamp', '')})
                recent = []
            blobs = []
            m = d.get('message') if isinstance(d.get('message'), dict) else {}
            pay = d.get('payload') if isinstance(d.get('payload'), dict) else {}
            content = m.get('content', d.get('content'))
            if isinstance(content, list):
                for b in content:
                    if not isinstance(b, dict):
                        continue
                    if b.get('type') == 'tool_use':
                        inp = b.get('input') or {}
                        if b.get('name') == 'Skill':
                            s = str(inp.get('skill', '')).split(':')[-1]
                            if s:
                                bump(res['used'], s, day); recent.append(s)
                        elif b.get('name') == 'Read':
                            mm = re.search(r'/skills/([A-Za-z0-9_.-]+)/SKILL\.md', str(inp.get('file_path', '')))
                            if mm:
                                s = mm.group(1); bump(res['used'], s, day); recent.append(s)
                        elif b.get('name') == 'Bash':
                            tool_blob = str(inp.get('command', ''))
                            blobs.append(tool_blob)
                            if 'gh pr create' in tool_blob:
                                res['pr'] = True
            elif isinstance(content, str) and '<command-name>' in content:
                blobs.append(content)  # a slash command typed by the user
            if pay.get('type') in ('function_call', 'custom_tool_call') and pay.get('name') in SHELL_TOOLS:
                tool_blob = shell_text(pay)
                blobs.append(tool_blob)
                if 'gh pr create' in tool_blob:
                    res['pr'] = True
            for t in blobs:
                for mm in CMD.finditer(t):
                    s = mm.group(1).split(':')[-1]
                    bump(res['cmds'], s, day); recent.append(s)
                for mm in READ.finditer(t):
                    s = mm.group(1)
                    bump(res['used'], s, day); recent.append(s)
    return res


def iso_epoch(ts):
    try:
        return calendar.timegm(time.strptime(ts[:19], '%Y-%m-%dT%H:%M:%S'))
    except ValueError:
        return time.time()  # keep a correction whose timestamp cannot be read


def load_cache(no_cache):
    if no_cache or not CACHE.exists():
        return {}
    try:
        d = json.loads(CACHE.read_text())
        return d['files'] if d.get('version') == VERSION else {}
    except (ValueError, KeyError, OSError):
        return {}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--days', type=int, default=7)
    ap.add_argument('--corrections', action='store_true', help='add the correction analysis')
    ap.add_argument('--top', type=int, default=8, help='skills shown in the correction analysis')
    ap.add_argument('--json', action='store_true')
    ap.add_argument('--no-cache', action='store_true')
    a = ap.parse_args()
    cutoff = time.time() - a.days * 86400
    cutoff_day = time.strftime('%Y-%m-%d', time.gmtime(cutoff))
    recent_day = time.strftime('%Y-%m-%d', time.gmtime(time.time() - 86400))  # today and yesterday, UTC
    known = installed()
    cache = load_cache(a.no_cache)
    fresh = {}
    results = []
    for src, root in (('claude', HOME / '.claude/projects'), ('codex', HOME / '.codex/sessions')):
        if not root.is_dir():
            continue
        for p in (root.glob('*/*.jsonl') if src == 'claude' else root.rglob('*.jsonl')):
            try:
                st = p.stat()
            except OSError:
                continue
            if st.st_mtime < cutoff:
                continue
            key = str(p)
            c = cache.get(key)
            if c and c['mtime'] == st.st_mtime and c['size'] == st.st_size:
                r = c['res']
            else:
                r = scan(p, src, time.strftime('%Y-%m-%d', time.gmtime(st.st_mtime)))
            fresh[key] = {'mtime': st.st_mtime, 'size': st.st_size, 'res': r}
            results.append(r)
    if not a.no_cache:
        CACHE.parent.mkdir(parents=True, exist_ok=True)
        keep = time.time() - 60 * 86400
        old = {k: v for k, v in cache.items() if k not in fresh and v['mtime'] >= keep and os.path.exists(k)}
        CACHE.write_text(json.dumps({'version': VERSION, 'files': {**old, **fresh}}))
    n = collections.Counter(r['kind'] for r in results)
    top_level = n['claude'] + n['codex']
    sess = {k: collections.Counter() for k in ('claude', 'codex', 'codex-sub')}
    calls = collections.Counter()
    last2 = collections.Counter()
    in_pr = collections.Counter()
    corr_by = collections.defaultdict(list)
    for r in results:
        used = {}
        recent_skills = set()
        for store, only_known in ((r['used'], False), (r.get('cmds', {}), True)):
            for s, days in store.items():
                if only_known and s not in known:  # slash commands share names with skills only when installed
                    continue
                n_in = sum(v for dd, v in days.items() if dd >= cutoff_day)  # uses inside the window
                if n_in:
                    used[s] = used.get(s, 0) + n_in
                    if r['kind'] != 'codex-sub' and any(dd >= recent_day for dd in days):
                        recent_skills.add(s)
        for s in recent_skills:
            last2[s] += 1  # once per session, even when a skill appears as a call and a command
        for s, c in used.items():
            sess[r['kind']][s] += 1
            calls[s] += c
            if r['pr'] and r['kind'] != 'codex-sub':
                in_pr[s] += 1
        if r['kind'] != 'codex-sub':
            for c in r['corr']:
                if c.get('ts') and iso_epoch(c['ts']) < cutoff:
                    continue
                for s in c['skills']:
                    if s in known:
                        corr_by[s].append(c)
    rows = []
    for s in sorted(known | set(calls)):
        top = sess['claude'][s] + sess['codex'][s]
        rows.append({'skill': s, 'sessions': top, 'claude': sess['claude'][s], 'codex': sess['codex'][s],
                     'subagent': sess['codex-sub'][s], 'last2d': last2[s], 'calls': calls[s], 'in_pr': in_pr[s],
                     'corrections': len(corr_by.get(s, []))})
    rows.sort(key=lambda r: (-r['sessions'], -r['subagent'], r['skill']))
    head = {'days': a.days, 'top_level_sessions': top_level, 'claude': n['claude'], 'codex': n['codex'],
            'codex_subagent_threads': n['codex-sub'], 'sessions_with_pr': sum(1 for r in results if r['pr'] and r['kind'] != 'codex-sub')}
    analysis = []
    if a.corrections:
        for s, items in sorted(corr_by.items(), key=lambda kv: -len(kv[1])):
            if s == '(none)':
                continue
            cats = collections.Counter(c for it in items for c in it['cats'])
            analysis.append({'skill': s, 'corrections': len(items), 'themes': dict(cats.most_common(3)),
                             'samples': [it['text'] for it in items[:3]]})
        analysis = analysis[:a.top]
    if a.json:
        print(json.dumps({**head, 'skills': rows, 'corrections': analysis}, ensure_ascii=False, indent=1)); return
    print(f"window {a.days} days | top-level sessions {top_level} (claude {n['claude']}, codex {n['codex']}) | "
          f"codex subagent threads {n['codex-sub']} | sessions with gh pr create {head['sessions_with_pr']}")
    print(f"{'skill':26}{'sessions':>9}{'claude':>8}{'codex':>7}{'subagt':>7}{'calls':>7}{'in PR':>7}{'2d':>5}{'fixes':>7}")
    for r in rows:
        if r['sessions'] or r['subagent'] or r['calls']:
            print(f"{r['skill'] + ('' if r['skill'] in known else '*'):26}{r['sessions']:>9}{r['claude']:>8}{r['codex']:>7}{r['subagent']:>7}{r['calls']:>7}{r['in_pr']:>7}{r['last2d']:>5}{r['corrections']:>7}")
    print('* = used in the window but not installed now')
    unused = [r['skill'] for r in rows if not (r['sessions'] or r['subagent'] or r['calls'])]
    print(f"unused in window ({len(unused)}): {', '.join(unused)}")
    if a.corrections:
        print('\ncorrections after a skill ran (inferred from the last turn; "fixes" column above):')
        for it in analysis:
            th = ', '.join(f'{k} {v}' for k, v in it['themes'].items())
            print(f"- {it['skill']}: {it['corrections']} | {th}")
            for t in it['samples']:
                print(f"    \"{t[:110]}\"")


if __name__ == '__main__':
    main()
