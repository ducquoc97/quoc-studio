# Areas

One row per area. Grep the heading and read only that row. Format: measure, tool, reference target, hand-off. A user's own target replaces any reference.

## Frontend speed
Measure LCP, INP, CLS, page weight, request count. Tool: Lighthouse, Playwright, DevTools trace. Target: Core Web Vitals LCP 2.5s, INP 200ms, CLS 0.1. Hand off to the `ui` skill.

## SEO
Measure Lighthouse SEO score, metadata, sitemap, structured data, server-rendered content. Tool: Lighthouse, curl. Target: score 100, no audit failures. Hand off to the frontend speed row.

## AI-crawler readability
Measure robots rules, llms.txt, and whether content shows without JavaScript. Tool: curl, a no-JS fetch. No settled standard exists, so report findings, not a pass mark. Hand off to SEO.

## Backend
Measure p50, p95, p99, throughput, N+1 queries. Tool: load generator, query log, profiler. Target: the user's SLO, else no regression against baseline. Hand off to the time and space complexity row.

## Time and space complexity
Measure at n, 2n, 4n, 8n, fit the slope on a log-log plot, compare with the expected big-O. Tool: timers, memory profiler. Target: slope matches the expected order. Hand off to the code owner.

## ML training
Measure samples per second, GPU use, time to target quality, peak memory. Tool: framework profiler, nvidia-smi. Target: same final quality in less time. Hand off to the ML inference row for the quality gate.

## ML inference
Measure p95 latency, tokens per second, batch throughput, quality on a frozen set. Tool: benchmark script, profiler. Target: quality gate passes, then fastest. Hand off to `llamacpp-speed` for llama.cpp.

## Build and CI
Measure cold and warm build time, cache hit rate, runner minutes. Tool: build timings, CI logs. Target: no regression against baseline. Hand off to the build-speed or ci-release skill when present.

## UI action latency
Measure click to feedback and click to real result. Tool: Playwright timestamps. Target: feedback under 100ms, real result under 400ms. Hand off to the `ui` skill.

## Memory
Measure peak and steady memory over repeated runs, and growth. Tool: heap profiler, /usr/bin/time -v. Target: no steady growth, no more than 10% above baseline. Hand off to the code owner.

## Cost
Measure calls, tokens, compute time, storage per run. Tool: provider usage logs, counters. Target: no more than baseline, or the user's budget. Unknown budget: ask the user.
