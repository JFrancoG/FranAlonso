---
name: franalonso-finish-subphase
description: Validate and close an approved FranAlonso subphase. Coordinate its specialist audits, evidence, Progress and Linear handoff at delivery time.
---

# Finish FranAlonso Subphase

This project workflow coordinates validation of the final diff. The named local reviewers fulfill the general iOS and
SwiftUI review roles in ADR 0011. Use their verdicts for subsequent authorized Git delivery.

## Validation

1. Re-read the approved proposal, active spec, ADRs and `docs/PULL_REQUEST_CHECKLIST.md`.
2. Inspect the final diff and verify that unrelated local work is excluded.
3. Check the Xcode MCP build, affected tests and diagnostics against the candidate sources, settings and destination.
   Run missing or invalidated checks through Xcode MCP. For documentation-only changes record the reason Xcode is N/A.
4. For SwiftUI scope, give the accessibility reviewer the per-flow evidence for the supported `Large`, `XXX Large`
   and `AX 5` variants, including for functional delivery. Identify missing variants or changed states.
5. Use the independent implementation verdict from `$franalonso-review-ios-standards` and, for UI, previews, visual
   resources, localization or accessibility, the verdict from `$franalonso-review-accessibility`. Launch each outstanding
   reviewer once, in parallel when both are due. Reuse a completed review only for the same gate and unaffected scope
   of the final diff. The earlier proposal review is a separate gate.
6. Fix valid findings that block the current gate; record eligible deferrals under ADR 0029. Repeat only the affected
   audit; repeat both for cross-scope corrections.
7. Run repository governance validators and inspect `git diff --check` plus secret-sensitive paths.

## Reconciliation

1. Update `docs/progress/phase-XX.md` with scope, RED/GREEN, build/tests/diagnostics, audits, remaining work and blockers.
   Link the per-flow accessibility matrix when it already contains the detailed results.
2. Keep `docs/Progress.md` to a short current snapshot.
3. Reconcile Linear with the real state. Do not mark Done when delivery or a gate required for that delivery remains.
   Under ADR 0029, functional delivery for the demo may close a subphase only after its authorized delivery and the
   explicit transfer of deferred accessibility work to a linked issue. The phase remains open while integral validation
   is pending; existing open work is not transferred automatically.
4. Verify Obsidian only when a separate note outside the repo is an approved source; the repo-root vault needs no copy.

Use [references/closeout-output.md](references/closeout-output.md) for the handoff.

## Progressive accessibility validation

ADR 0029 preserves accessible construction, static/focused review, representative affected previews and technical
validation. Only the exhaustive/manual matrix and recorded accessibility defects may be deferred. The linked issue
must identify the owner, retained evidence, remaining checks/defects and trigger: feedback and stabilization of each
flow, always before the first candidate for real use. Preserve `Falla`, `Pendiente` and `Limitado`; deferral is neither
`N/A` nor a pass. Reuse accepted evidence and retest by impact.

Data integrity, data loss, privacy, functional regressions and defects preventing operation of the demo remain blocking.
A pass for the functional gate never establishes a pass for integral accessibility validation.

## Delivery boundary

Do only the delivery action explicitly requested. “Commit and push” does not authorize PR, merge, branch deletion,
Linear Done, live activation or the next subphase.
