# Release levers

| Lever | How | Watch for |
|---|---|---|
| Cache keys | Include platform, architecture, toolchain and lockfile | Use compatible restore prefixes, trusted writers and revalidate dependencies; verify reachable hits across tag scopes |
| Cancel superseded runs | Group by workflow and ref, or shared publish target when workflows publish to the same target | Use only when the release contract tolerates replacement, queue overflow and enqueue order; otherwise preserve releases and report unresolved recovery |
| Changed paths | Dependency-aware conditions on optional jobs only, using the previous release or a validated caller base | Run when the diff is unknown; tag pushes ignore native path filters |
| Minimal matrix | Keep only the OS and versions the release ships | Name every cut target in the report |
| Prebuilt toolchain or container | Image with compilers and tools baked in, pinned by digest | Image pull time can exceed install time |
| Timeouts | `timeout-minutes` on every job, about 2 times the median | A hung job otherwise bills for hours |
| Shallow checkout | `fetch-depth: 1` unless the build reads history | Version tools often read tags |
| Pin actions | By commit SHA, with least-privilege `permissions` | Unpinned actions can change under you |

