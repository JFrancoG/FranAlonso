---
name: ios-accessibility-implementation
description: Implement or fix SwiftUI screens and reusable components in FranAlonso so applicable WCAG 2.2 A/AA criteria, WCAG2ICT guidance, Apple accessibility conventions, and ADR 0022 evidence are addressed by construction. Use whenever UI, interaction, visual resources, localization, previews, or accessibility behavior changes.
---

# iOS Accessibility Implementation

Read ADRs 0022 and 0029 and `docs/accessibility/WCAG22_AA_IOS.md`. Apply only criteria relevant to the affected surface, but
classify every conditional criterion instead of silently ignoring it.

## Implement by construction

1. Start from native SwiftUI controls and semantics. Expose accurate label, value, hint only when useful, traits, state,
   actions, grouping and heading structure.
2. Keep the accessible name aligned with visible text so Voice Control can target it. Hide decoration, not information.
3. Define logical reading/focus order and restore focus after navigation, sheets, errors and destructive confirmation.
4. Announce meaningful asynchronous status and validation errors without moving focus unnecessarily.
5. Support Dynamic Type through AX 5 without clipping, overlap or lost actions. Scale significant custom geometry and
   avoid double-scaling system metrics.
6. Provide 44×44 pt interactive targets, sufficient contrast and non-color cues across four appearance combinations;
   verify them with the evidence required for the current gate.
7. Provide simple alternatives to drag, multipoint, path-based, motion-only and time-dependent interactions.
8. Respect Increase Contrast, Differentiate Without Color, Reduce Motion and Reduce Transparency.
9. Support relevant orientations, iPad multitasking/window sizes, keyboard/pointer and RTL/localized long content.
10. Keep validation/business logic outside View and cover extracted behavior with Swift Testing.

## Evidence

- For the ADR 0029 functional demo gate, render and inspect affected screens in Xcode-supported `Large`, `XXX Large`
  and `AX 5` variants under ADR 0011, using representative states/appearances and static/focused checks. Reuse accepted
  evidence and repeat checks according to impact.
- Complete the remaining exhaustive matrix, Accessibility Inspector and applicable manual runtime passes for VoiceOver,
  Voice Control, Switch Control or Full Keyboard Access for integral validation. Previews cannot prove these behaviors.
- Update one evidence record per affected screen or flow using the matrix template. If it lives in
  `docs/accessibility/evidence/`, link it from `docs/progress/phase-XX.md`.
- Hand the final diff, render artifacts, variants/states and manual limitations to the closeout coordinator for the
  independent accessibility audit. Keep the artifacts available for inspection.

ADR 0029 permits deferring the exhaustive/manual matrix and known accessibility defects to a linked issue with an
owner and recovery after feedback and stabilization of each flow, before the first candidate for real use. Preserve
their `Falla`, `Pendiente` or `Limitado` results; do not label them `N/A` or passed. Accessible construction, technical
validation, privacy, data integrity and functional regression checks remain required. Defects preventing operation of
the demo still block its functional gate.

See [references/review-order.md](references/review-order.md) for a fast inspection sequence.
