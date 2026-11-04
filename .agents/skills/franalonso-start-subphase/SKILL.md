---
name: franalonso-start-subphase
description: Prepare the opening proposal for a FranAlonso phase or subphase. Includes the mandatory independent review before executable feature, fix or chore work.
---

# Start FranAlonso Subphase

Use this project workflow for the start gate. If a generic preflight already located the Linear item, branch or baseline,
reuse that evidence after checking that it still describes the current worktree and scope. Finish at the proposal handoff.

## Gate

1. Read `AGENTS.md`, `docs/specs/01_constitution.md`, `docs/DEVELOPMENT_GUIDE.md`, the active spec and applicable
   accepted ADRs.
2. Inspect `git status`, branch, recent history and overlapping local changes. Preserve unrelated work.
3. Inspect the real target, SDK, Swift version, concurrency settings and relevant code/configuration.
4. Verify Xcode MCP. Verify Linear and compare its phase/subphase state with `docs/Progress.md`.
5. Establish the latest trustworthy build/test/diagnostic baseline without rerunning irrelevant work.
6. Research only unstable or uncertain technical choices, preferring repository authority and official primary sources.
7. Write the exact proposal: behavior, files/areas, alternatives, risks, TDD plan, validation and explicit exclusions.
8. Give one fresh read-only `ios-standards-reviewer` the proposal, exact scope and sources. It applies
   `$franalonso-review-ios-standards` in proposal mode. Resolve valid findings before requesting owner approval.
9. Record blockers. Do not treat connector availability, local tests or scaffolding as live-service readiness.

Use [references/gate-output.md](references/gate-output.md) for the compact handoff shape.

## Stop conditions

Stop for owner direction before code if the proposal requires an unapproved ADR, dependency, unsafe concurrency escape,
target increase, cloud/live activation, destructive Git action or material scope expansion.

Approval authorizes only the presented implementation. Commit, push, PR, merge, Linear completion and the next subphase
remain separate actions.
