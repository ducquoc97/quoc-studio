---
name: production-gaps
description: Find production failure gaps and reference projects before planning a code change. Use at the start of a task that changes code, and when the design touches data, concurrency, access, cost, or rollout.
---

# Production gaps

Read the request, domain docs, and existing code first. State the user outcome, constraints, and assumptions.

## Gaps

Trace the user flow through the relevant failures in access, privacy, data integrity, timeouts, retries, duplicate or concurrent actions, partial failure, load, cost, dependencies, observability, migration, rollout, rollback, and recovery. For each material gap, give a failure scenario, user impact, proposed safeguard, and acceptance check. Separate required safeguards from optional or deferred work. For docs and mechanical edits, mark `n/a: <reason>`.

## References

Research unfamiliar capabilities and consequential designs the repo does not already address. Find comparable GitHub projects and inspect their source, tests, and operational docs. Cite code at a commit and say what decision it changes, the rejected alternatives, the tradeoffs, and the fit with this repo. Adapt the smallest useful pattern. Check licenses before reuse.

Favor maintained projects with documented production use and relevant incident history. Source and date claims about longevity, users, or revenue, and mark unavailable facts unknown. Stars and business success alone do not prove code quality. Stop when the decision has enough evidence. If research is skipped or inconclusive, say why and how to verify the local design. Never invent evidence.

## Scope

Resolve reversible choices yourself. Surface material product, data, cost, or compatibility decisions before implementing dependent work, and continue independent work. Treat inferred requirements as assumptions and keep speculative features out of scope.

The plan is ready when each material gap has a safeguard or an explicit unresolved decision. Carry the safeguards and acceptance checks into review and the `real-test` skill.
