# Release levers

Apply only to independent optional release work, preserving shared jobs, callers, settings and validation dependencies.

| Lever | How | Watch for |
|---|---|---|
| Cache keys | Include platform, architecture, toolchain and lockfile | Use compatible restore prefixes, trusted writers and revalidate dependencies; verify reachable hits across tag scopes |
| Cancel superseded runs | Group by workflow and ref, or shared publish target when workflows publish to the same target | Use only when the release contract tolerates replacement, queue overflow and enqueue order; otherwise preserve releases and report unresolved recovery |
| Changed paths | Dependency-aware conditions on optional jobs only, using the previous release or a validated caller base | Run when the diff is unknown; tag pushes ignore native path filters |
| Minimal matrix | Remove only optional targets absent from the frozen release contract and validation dependency graph | Name every cut target in the report |
| Prebuilt toolchain or container | Image with compilers and tools baked in, pinned by digest | Image pull time can exceed install time |
| Timeouts | Adjust only in-scope jobs while preserving release behavior | A hung job otherwise bills for hours |
| Shallow checkout | `fetch-depth: 1` unless the build reads history | Version tools often read tags |
| Pin actions | By commit SHA, with least-privilege `permissions` | Unpinned actions can change under you |
