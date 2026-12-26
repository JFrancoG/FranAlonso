# Changelog

All notable changes to this project are documented in this file.

## [Unreleased]

### Added

- 2026-12-26 | ✨ feat(demo): launch iPad practice from Home

- 2026-12-26 | ✨ feat(demo): rehearse counter sales

- 2026-12-26 | ✨ feat(categories): require service transfers

- 2026-12-26 | ✨ feat(checkout): itemize discounts at payment

- 2026-12-26 | ✨ feat(sales): review discounts before saving

- 2026-12-26 | ✨ feat(a11y): guide category transfers and deletion

- 2026-12-26 | ✨ feat(categories): rename and retire groups safely

- 2026-12-25 | ✨ feat(a11y): guide independent backup setup

- 2026-12-25 | ✨ feat(backup): relocate recovered inventory backups

- 2026-12-25 | ✨ feat(a11y): clarify backup choices and refocus errors

- 2026-12-25 | ✨ feat(restore): resume backups by reference

- 2026-12-25 | ✨ feat(a11y): guide recovered stock deliveries

- 2026-12-25 | ✨ feat(restore): receive stock after recovery

- 2026-12-25 | ✨ feat(a11y): guide backup folder changes

- 2026-12-25 | ✨ feat(backup): rescue a paused stock adjustment

- 2026-12-24 | ✨ feat(a11y): guide recovered stock adjustments

- 2026-12-24 | ✨ feat(restore): resume isolated stock updates

- 2026-12-24 | ✨ feat(a11y): guide backup resumption

- 2026-12-24 | ✨ feat(backup): resume from a verified pair

- 2026-12-24 | ✨ feat(restore): find the key by folder

- 2026-12-24 | ✨ feat(backup): show record upload status

- 2026-12-24 | ✨ feat(a11y): distinguish paused backup records

- 2026-12-24 | ✨ feat(backup): automate backup records

- 2026-12-24 | ✨ feat(restore): check the expected backup

- 2026-12-24 | ✨ feat(backup): save a separate backup record

- 2026-12-24 | ✨ feat(restore): open a renamed backup by key

- 2026-12-24 | ✨ feat(backup): show key upload status

- 2026-12-24 | ✨ feat(recovery): verify automatic payment counts

- 2026-12-24 | ✨ feat(a11y): show payment status in backups

- 2026-12-24 | ✨ feat(recovery): handle downloads and conflicts

- 2026-12-24 | ✨ feat(a11y): flag older backups during review

- 2026-12-24 | ✨ feat(recovery): verify backups by rebuilding them

- 2026-12-24 | ✨ feat(a11y): retry backup from the same folder

- 2026-12-23 | ✨ feat(a11y): show backup checks and retry guidance

- 2026-12-23 | ✨ feat(recovery): check automatic backups on demand

- 2026-12-23 | ✨ feat(a11y): announce backup upload status

- 2026-12-23 | ✨ feat(recovery): find a backup by key

- 2026-12-23 | ✨ feat(recovery): check backup upload status

- 2026-12-23 | ✨ feat(counter): add accessible backup controls

- 2026-12-23 | ✨ feat(recovery): verify automatic demo backups

- 2026-12-23 | ✨ feat(counter): compose inventory and manual checkout

- 2026-12-23 | ✨ feat(inventory): track balances and edit catalogue items

- 2026-12-23 | ✨ feat(recovery): protect and restore demo snapshots

- 2026-12-23 | ✨ feat(billing): read retained receipts and invoices

- 2026-12-23 | ✨ feat(i18n): localize counter and recovery flows

- 2026-12-23 | ✨ feat(dictation): interpret reviewed form input on device

- 2026-12-23 | ✨ feat(catalog): persist categories and search by group

- 2026-10-04 | 📝 docs(billing): record series adjustment delivery
  Records merged PR62, verified functional PLU-111 completion and safe branch cleanup.
  Preserves exact validated sources, known tooling limits, accessibility debt and separate live gates.

- 2026-10-04 | ✨ feat(billing): adjust future series through an audited advance
  Requires explicit administrative authority and the exact expected head before advancing a shared billing counter.
  Atomically records one immutable audit and replays its original acceptance after later allocations.
  Preserves issued documents and keeps administrative composition inactive pending the separate live authority gate.

- 2026-10-04 | 📝 docs(sales): record sale closure delivery
  Records merged PR61, accepted validation by source identity and functional PLU-109 completion.
  Preserves integral accessibility and remaining manual evidence in PLU-110, with phase13 and live gates open.

- 2026-10-04 | ✨ feat(sales): close billed sales from Workday
  Atomically closes a paid sale against its correlated confirmed document and retained valid PDF, with one causal update.
  Recovers document progress across dismissal and reopening, and moves accepted sales from Workday to read-only History.
  Enables the isolated Develop demonstration with independent synthetic series and visibly nonfiscal PDFs.
  Keeps normal remote services gated and integral accessibility validation separately in PLU-110.

- 2026-10-04 | ✨ feat(billing): compose manual document email
  Prepares an authorized ephemeral draft from a retained final PDF, with an explicit recipient and editable es/en copy.
  Contains native Mail presentation, cancellation and completion behind one async boundary; queued is not delivery.
  Keeps composition inactive and tracks configured Mail and integral accessibility validation separately in PLU-108.

- 2026-10-04 | ✨ feat(billing): persist recoverable documents
  Saves sealed requests, confirmed documents, exact PDFs, upload attempts and receipts before publishing final success.
  Recovers the same binding after cancellation or restart through one authorized local snapshot and additive schema 5.
  Keeps normal/demo factories inactive for this pipeline and preserves separate email, sale-closure and live gates.

- 2026-10-04 | ✨ feat(billing): store PDFs idempotently
  Binds each confirmed document to its exact prepared PDF at a stable private principal/document path.
  Replays one immutable simulated remote acceptance and rejects changed bindings without overwriting bytes.
  Preserves revocable authorization, neutral errors and recovery; production Storage and durable state remain gated.

- 2026-10-03 | ✨ feat(billing): render tickets and invoices
  Projects confirmed paid snapshots with captured terms and exact complete-sale calculations on unchanged A4 templates.
  Paginates every description and line, repeats confirmed headers and invoice recipients, and keeps totals/signature final-only.
  Keeps the rendering factory inactive and retains integral accessibility, fiscal and physical-protection gates.

- 2026-10-03 | ✨ feat(billing): add deterministic PDF rendering
  Renders complete planned A4 pages with confirmed headers, selectable text and an optional proportional signature.
  Rejects invalid resources and text overflow without returning partial bytes; drawing remains outside MainActor.
  Keeps commercial and fiscal projection, real-template review and live composition behind their separate gates.

- 2026-10-03 | ✨ feat(billing): load validated billing assets
  Validates unchanged A4 PDF templates and optional private PNG/JPEG signatures under protected shell authorization.
  Preserves accepted signatures across failed replacement, reopening and interleaved repository instances.
  Keeps complete file protection and backup exclusion mandatory; physical protection remains to be verified.

- 2026-10-03 | ✨ feat(billing): add fiscal document selection
  Adds ticket/invoice selection, validated immutable fiscal recipients and protected local client prefill.
  Preserves legacy requests, ticket privacy and paid sales on cancel; preparation allocates no document number.
  Functional demo delivery retains integral accessibility work in PLU-101 and the documented Stock test failure.

- 2026-10-03 | ✨ feat(billing): coordinate document state
  Coordinates one observable reservation state and a ViewModel facade without duplicate mutable projections.
  Preserves sealed requests, explicit retries, cancellation recovery and terminal close while fencing stale results.

- 2026-10-03 | ✨ feat(billing): reserve documents atomically
  Allocates the request binding, immutable document and family counter together in one Firestore transaction.
  Replays confirmed paid requests without writes and recovers interrupted or cancelled responses without another number.
  Uses exact Codable transport and a resolved server timestamp; live composition and Rules remain gated.

- 2026-10-03 | ✨ feat(billing): add idempotent document reservation
  Adds a provider-independent atomic reservation contract and one-attempt use case for immutable paid requests.
  Preserves full correlation, neutral failures and cancellation with explicit recovery after a lost response.
  Leaves real remote atomicity and persistence to the next billing subphases.

- 2026-10-03 | ✨ feat(billing): model paid requests and local states
  Separates immutable paid-sale requests, confirmed numbered records and recoverable pending/failed states.
  Preserves request identity and snapshots across retries and replay; rejects conflicting allocations without comparing clocks.

- 2026-10-03 | ✨ feat(sales): compensate stock on sale void
  Commits a closed sale reversal, its causal upsert and immutable per-line inverses in one local save.
  Preserves originals across replay, rollback and restart; concurrent reversal identities conflict without adding stock twice.
  Adds compensation-only local v3 and remote v2 payloads while preserving historical formats and schema 4.

- 2026-10-02 | ✨ feat(stock): synchronize immutable movements
  Adds an independent immutable Stock feed with durable cursor, conflicts, retries and exact payload acknowledgement.
  Preserves signed inventory and ledger bytes across replay, cancellation and schema 1/2/3→4 migration; sync stays inactive.

- 2026-10-02 | ✨ feat(sales): make local payment atomic
  Commits payment, its causal upsert and captured stock consumptions in one local save with complete rollback.
  Repairs missing immutable events on replay and publishes Sales/Products only after durable acceptance.

- 2026-10-02 | ✨ feat(sales): add idempotent stock movements
  Creates one immutable consumption per product-linked sale line with stable identity and original payment trace.
  Retains manual payloads and accepted history across retry, cancellation and reopening; atomic payment follows in 12.6.

- 2026-10-02 | ✨ feat(sales): confirm stock before sale payment
  Adds service progress and cash/card selection, with explicit continuation for deficit or unknown stock.
  Retains payment identity across retries and accepted sale recovery; integral accessibility remains in PLU-91.

- 2026-10-02 | ✨ feat(sales): display accessible stock warnings
  Shows localized, non-blocking per-line projected stock warnings with adaptive red text and a decorative symbol.
  Deduplicates current warning announcements; functional demo delivery retains integral accessibility work in PLU-89.

- 2026-10-02 | ✨ feat(sales): refresh sale draft stock warnings
  Reads each linked product once and refreshes advisory impacts after accepted draft changes or explicit refresh.
  Fences stale results and keeps accepted sales intact when inventory reading fails or is cancelled.

- 2026-10-02 | ✨ feat(sales): analyze sale stock impact
  Reuses the stock policy through a pure sale use case, preserving cumulative per-line projections and advisory warnings.
  Propagates missing inventory, duplicate identity and overflow without reserving or changing physical stock.

- 2026-10-02 | ✨ feat(sales): add sales history and terminal detail
  Separates closed and voided sales from Workday, with filters, captured-term search and original closure ordering.
  Preserves original amounts, payment/document references and compensating-void trace in read-only detail.
  Functional demo delivery retains integral accessibility work in PLU-84; no closure/stock/live writer added.

- 2026-10-02 | ✨ feat(sales): register local sale payments
  Accepts cash or card with caller-retained payment identity and timestamp.
  Preserves commercial snapshots, later document/reversal metadata and durable recovery across exact retries.

- 2026-10-02 | ✨ feat(sales): add global and line sale discounts
  Adds an exact localized editor with independent line promotions and a provisional global discount.
  Preserves the captured calculation policy and historical payload versions without a SwiftData schema change.

- 2026-10-02 | ✨ feat(sales): add service selection to sale drafts
  Adds active catalogue search and type filters to editable sale drafts.
  Freezes commercial terms before acceptance and preserves line identity during retry and cancellation.

- 2026-10-01 | ✨ feat(sales): add workday and operational detail screens
  Adds the operational workday board and contextual draft or read-only detail screens.
  Preserves accepted edits on close, confirms removal and discard, and provides an isolated workday demo.

- 2026-10-01 | ✨ feat(sales): coordinate workday and sale detail
  Projects operational sales and stable navigation sessions through observable presentation facades.
  Retains one accepted draft Store and provides read-only inspection without granting mutation capabilities.

- 2026-10-01 | ✨ feat(sales): coordinate accepted sale drafts
  Coordinates local draft creation, recovery, line edits, client association, discounts and durable discard.
  Calculates before acceptance and publishes the accepted snapshot and amounts together; fences late results on close.

- 2026-10-01 | ✨ feat(sales): complete deterministic sale calculations
  Certifies decimal precision, line discounts and included tax before aggregating immutable sale snapshots.
  Preserves ordinary fractional rounding and rejects overflow or silent monetary loss at coefficient boundaries.

- 2026-10-01 | ✨ feat(sales): complete local draft lifecycle
  Creates, reads, updates and discards local sale drafts through the existing causal persistence layer.
  Preserves captured terms and rejects obsolete, conflicted, discarded or progressed snapshots.

- 2026-10-01 | ✨ feat(assistant): add on-device service drafts
  Adds local Foundation Models classification and literal extraction for the isolated Develop service demo.
  Keeps proposals reversible, absent fields unchanged and persistence behind the existing visual Save action.

- 2026-09-30 | ✨ feat(services): prepare sale selection
  Filters active offerings and selects immutable commercial snapshots from the current local catalogue.

- 2026-09-30 | ✨ feat(services): select linked products
  Adds native type and active-product selection with recoverable drafts and contextual save validation.

- 2026-09-30 | ✨ feat(services): add catalogue screens
  Adds searchable commercial services, localized forms and repeatable linked-product demo data.

- 2026-09-29 | ✨ feat(services): coordinate list and form state
  Adds complete commercial drafts, exact localized decimals and protected contextual form sessions.

- 2026-09-29 | ✨ feat(services): validate linkable products
  Filters active products and rejects stale commercial links while preserving historical services.

- 2026-09-29 | ✨ feat(services): add catalogue commands
  Validates editable commercial profiles and preserves exact prices, current state and causal local acceptance.

- 2026-09-29 | ✨ feat(stock): observe local low-stock state
  Derives low-stock and recovery from an explicit minimum, sharing committed changes with catalogue observation.

- 2026-09-29 | ✨ feat(stock): add adjustment screens
  Adds contextual stock entry and withdrawal, protected retry sessions and repeatable demo balances.

- 2026-09-29 | ✨ feat(stock): add durable idempotent adjustments
  Preserves append-only movements across migration and restart, derives exact balances and protects unbound stores.

- 2026-09-29 | ✨ feat(products): add catalogue and product forms
  Adds searchable product screens, protected drafts, deactivation and an isolated demo catalogue.

- 2026-09-29 | ✨ feat(products): coordinate list and form state
  Adds observable list/form state, stable sessions and caller-context mutations with cancellation protection.
- 2026-09-29 | ✨ feat(products): add CRUD and local search
  Validates editable names, preserves inactive profiles and accepts causal local writes without restoring tombstones.
- 2026-09-29 | ✨ feat(demo): add reusable isolated client demo
  Includes repeatable in-memory clients, real consent flows, lost-response recovery and a localized demo marker.
- 2026-09-29 | ✨ feat(clients): add recoverable client activation
  Activates only from a retained initial-document receipt and preserves recovery, retries and concurrent edits.
- 2026-09-29 | ✨ feat(clients): integrate consent review flow
  Includes recoverable signing, concurrent-edit protection and progressive accessibility validation under ADR 0029.
- 2026-09-13 | ✨ feat(clients): persist signed documents
- 2026-09-13 | ✨ feat(clients): add versioned signed documents
- 2026-09-13 | ✨ feat(clients): add ephemeral signature capture

### Maintenance

- 2026-10-03 | 📝 docs(billing): record 13.6 delivery
  Records PR55 integration, PLU-102 functional closure and verified branch cleanup.
  Retains the prior Stock test failure, pending physical protection and open phase/accessibility work.

- 2026-09-30 | 📦 build(xcode): apply recommended settings
  Records Xcode 27.2 upgrade checks and enables the nonlocalized-text analyzer in all four configurations.

- 2026-09-30 | 🔧 chore(app): organize files and update Firebase
  Groups App composition, startup, persistence, presentation and demo sources by responsibility.
  Updates the existing Firebase dependency to resolved 12.19.2 and its compatible transitive versions.

- 2026-09-10 | 📦 build(config): move app metadata to build settings

### Fixed

- 2026-12-26 | 🐛 fix(billing): improve document accessibility

- 2026-12-26 | 🐛 fix(sales): clarify lines and improve contrast

- 2026-12-26 | 🐛 fix(inventory): avoid duplicate product names

- 2026-12-26 | 🐛 fix(a11y): improve counts and review return

- 2026-12-24 | 🐛 fix(restore): recheck the first selected file

- 2026-12-24 | 🐛 fix(backup): detect key changes during checks

- 2026-12-24 | 🐛 fix(recovery): keep backup key folders separate

- 2026-12-24 | 🐛 fix(recovery): retry pending backup checks

- 2026-12-23 | 🐛 fix(recovery): reject outdated iCloud files

- 2026-12-23 | 🐛 fix(startup): guard store opening and ownership claims

- 2026-09-30 | 🐛 fix(localization): complete English coverage
  Completes English translations and checks all 409 translatable entries in English and Spanish.
  Adds compiled-resource regression tests, preserves app identity per environment and aligns targets to iOS 27.

- 2026-09-10 | 🐛 fix(clients): improve confirmation and retry controls

### Documentation

- 2026-12-26 | 📝 docs(qa): record iPad demo validation

- 2026-12-26 | 📝 docs(qa): record the counter rehearsal

- 2026-12-26 | 📝 docs(qa): record service transfer checks

- 2026-12-26 | 📝 docs(qa): record discount and payment checks

- 2026-12-26 | 📝 docs(counter): record Fran's latest decisions

- 2026-12-26 | 📝 docs(qa): record category transfer checks

- 2026-12-25 | 📝 docs(qa): record read-only recovery trials

- 2026-12-25 | 📝 docs(qa): record three-folder recovery trials

- 2026-12-25 | 📝 docs(qa): record stock delivery recovery trials

- 2026-12-25 | 📝 docs(counter): record Fran’s workflow decisions

- 2026-12-25 | 📝 docs(qa): record backup rescue trials

- 2026-12-24 | 📝 docs(qa): record inventory recovery trials

- 2026-12-24 | 📝 docs(qa): record backup restart trials

- 2026-12-24 | 📝 docs(qa): record key folder recovery trials

- 2026-12-24 | 📝 docs(qa): document automatic record recovery

- 2026-12-24 | 📝 docs(qa): record backup verification trials

- 2026-12-24 | 📝 docs(qa): record key and file recovery trials

- 2026-12-24 | 📝 docs(qa): record backup revalidation trials

- 2026-12-24 | 📝 docs(qa): record payment recovery trials

- 2026-12-24 | 📝 docs(qa): record backup conflict trials

- 2026-12-24 | 📝 docs(qa): record backup reconstruction trials

- 2026-12-24 | 📝 docs(qa): record backup retry checks

- 2026-12-23 | 📝 docs(qa): record backup checks and recovery trials

- 2026-12-23 | 📝 docs(qa): record automatic recovery checks

- 2026-12-23 | 📝 docs(qa): record cross-device backup checks

- 2026-12-23 | 📝 docs(qa): record counter checks and outstanding work

- 2026-12-23 | 📝 docs(roadmap): prioritize inventory and manual billing

- 2026-11-04 | 📝 docs(skills): streamline subphase reviews

- 2026-10-04 | 📝 docs(billing): record email delivery
  Records PR60 integration, automatic PLU-107 completion and safe branch cleanup with unchanged validated sources.
  Keeps configured Mail and integral accessibility in PLU-108, with phase 13 and active integration gates open.

- 2026-10-04 | 📝 docs(billing): record 13.10 delivery
  Records PR59 merge, automatic Linear completion, reviewed evidence and safe branch cleanup.
  Preserves inactive composition, open phase and integral accessibility, physical-protection and live gates.

- 2026-10-04 | 📝 docs(billing): record storage delivery
  Records PR58 integration, verified PLU-105 Done and safe branch cleanup with unchanged validated sources.
  Preserves the simulated Storage evidence, accessibility debt and separate durable-state/live gates.

- 2026-10-03 | 📝 docs(billing): record 13.8 delivery
  Records PR57 merge, automatic PLU-104 completion and safe feature-branch cleanup with validated source identity.
  Retains phase 13, accessibility debt and separate physical-protection, fiscal, live and next-subphase gates.

- 2026-10-03 | 📝 docs(billing): record 13.7 delivery
  Records PR56 integration, PLU-103 completion and safe branch cleanup with the validated renderer unchanged.
  Preserves the open phase, physical-protection and accessibility limits and the separate 13.8/live gates.

- 2026-10-03 | 📝 docs: record fiscal form delivery
  Records PR54 integration, PLU-100 functional completion, exact tested source parity and verified branch cleanup.
  Keeps PLU-101 accessibility work and phase13 open while preserving the final inherited Stock suite failure.

- 2026-10-03 | 📝 docs: record billing state delivery
  Records PR53 integration, PLU-99 completion, exact tested source parity and verified branch cleanup.
  Keeps phase13 open with separate fiscal-form, persistent-document and live gates.

- 2026-10-03 | 📝 docs: record atomic billing delivery
  Records PR52 merge, PLU-98 completion and verified branch cleanup for subphase13.3.
  Reuses the exact tested Billing sources and preserves phase, backend and accessibility validation boundaries.

- 2026-10-03 | 📝 docs: record billing reservation delivery
  Records PR51 integration, PLU-97 completion, exact tested source parity and verified branch cleanup.
  Preserves the observed Stock test intermittence and the separate Firestore, final-document and live gates.

- 2026-10-03 | 📝 docs: record billing domain delivery
  Records PR50 integration, PLU-96 completion and branch cleanup with exact tested source parity.
  Keeps phase 13 open and preserves the independent numbering, final-document and live gates.

- 2026-10-03 | 📝 docs: record sale stock compensation delivery
  Records PR49 merge, PLU-95 completion, verified source parity and branch cleanup.
  Keeps phase 12 open with integral accessibility debt and separate live/financial gates.

- 2026-10-02 | 📝 docs: record immutable stock sync delivery
  Records PR48 delivery, schema 4 evidence and PLU-94 closure while retaining phase 12 accessibility and live gates.

- 2026-10-02 | 📝 docs: record atomic sale payment delivery
  Records PR47, the verified merge, PLU-93 Done and preserved native validation evidence for12.6.
  Keeps the parent phase, integral accessibility debt and subsequent subphase gates open.

- 2026-10-02 | 📝 docs: record sale stock movement delivery
  Records merged PR46, PLU-92 completion and branch cleanup while preserving the validated implementation.
  Keeps Phase12, existing accessibility debt and the atomic payment gate open.

- 2026-10-02 | 📝 docs: record sale confirmation delivery
  Records PR45 integration, PLU-90 functional demo closure and retained integral accessibility debt in PLU-91.

- 2026-10-02 | 📝 docs: record stock warning delivery
  Records PR44 integration, PLU-88 functional demo closure and retained integral accessibility debt in PLU-89.

- 2026-10-02 | 📝 docs: record sale draft stock delivery
  Records merged PR43, PLU-87 completion, preserved validation and the open Phase 12 gate.

- 2026-10-02 | 📝 docs: record sale stock impact delivery
  Records PR42, PLU-86 completion and branch cleanup while keeping Phase12 and later stock/payment gates open.

- 2026-10-02 | 📝 docs: record sales history delivery
  Records merged PR41, functional PLU-83 closure, branch cleanup and retained PLU-84 accessibility work.

- 2026-10-02 | 📝 docs(delivery): close sale payment delivery
  Records PR40, verified merge/source parity and the completed PLU-82 delivery.
  Keeps phase11, existing accessibility work and the next history gate open.

- 2026-10-02 | 📝 docs(delivery): close sale discount delivery
  Records PR 39 integration, functional PLU-80 closure and branch cleanup.
  Keeps commercial ratification and PLU-81 accessibility evidence pending; payment registration is next.

- 2026-10-02 | 📝 docs(delivery): close service selector delivery
  Records PR38, PLU-78 completion and verified branch cleanup.
  Retains PLU-79 integral accessibility validation and the active Phase 11 gate.

- 2026-10-01 | 📝 docs(delivery): close workday screen delivery
  Records PR37, PLU-76 completion and verified branch cleanup; phase11 and accessibility debt PLU-77 remain open.

- 2026-10-01 | 📝 docs(delivery): close workday facade delivery
  Records PR36, PLU-75 completion and verified branch cleanup; phase11 remains active with 11.5 pending.

- 2026-10-01 | 📝 docs(delivery): close draft store delivery
  Records PR35, PLU-74 completion and verified branch cleanup; phase11 remains active with 11.4 pending.

- 2026-10-01 | 📝 docs(delivery): close calculator delivery
  Records PR34, PLU-73 completion and verified branch cleanup; phase11 remains active with 11.3 pending.

- 2026-10-01 | 📝 docs(delivery): close sale draft delivery
  Records PR33, PLU-72 completion and verified branch cleanup; phase11 remains active.

- 2026-10-01 | 📝 docs(delivery): close service draft delivery
  Records PR32, PLU-47 functional completion and verified branch cleanup while retaining PLU-70 accessibility debt.

- 2026-09-30 | 📝 docs(delivery): close App maintenance
  Records PR31, PLU-69 completion and verified branch cleanup after the App and Firebase delivery.

- 2026-09-30 | 📝 docs(delivery): close service selection
  Records PR30 delivery and the remaining phase10 accessibility gate.

- 2026-09-30 | 📝 docs(delivery): close linked product selector
  Records PR29 delivery and retained accessibility debt before service selection work.

- 2026-09-30 | 📝 docs(delivery): close service screens
  Records PR28, verified merge and branch cleanup before the linked-product selector.

- 2026-09-29 | 📝 docs(delivery): close service view models
  Records PR27, verified merge and branch cleanup before service screens.

- 2026-09-29 | 📝 docs(delivery): close linked-product contracts
  Records PR26, verified merge and branch cleanup before service view models.

- 2026-09-29 | 📝 docs(delivery): close service sync integration
  Records PR25, verified merge and branch cleanup before linked-product contracts.

- 2026-09-29 | 📝 docs(delivery): close service contracts
  Records PR24, verified merge, branch cleanup and the separate 10.2 integration gate.

- 2026-09-29 | 📝 docs(delivery): close low-stock observation

- 2026-09-29 | 📝 docs(delivery): close stock adjustment screens

- 2026-09-29 | 📝 docs(delivery): close stock adjustments

- 2026-09-29 | 📝 docs(delivery): close product screens
  Records PR20, functional closure and retained accessibility debt before stock adjustments.

- 2026-09-29 | 📝 docs(delivery): close product view models
- 2026-09-29 | 📝 docs(delivery): close product data subphases
- 2026-09-29 | 📝 docs(delivery): close PLU-46 after merge
- 2026-09-29 | 📝 docs(plan): publish the approved demo sequence
  Records ADR 0030, the reusable demo base, early Foundation Models Service draft and deferred optional-photo flow.
- 2026-09-29 | 📝 docs(delivery): close PLU-42 after merge
- 2026-09-29 | 📝 docs(delivery): record activation smoke
  Records the isolated activation/retry walkthrough, exact harness removal and PR #15 validation.
- 2026-09-29 | 📝 docs(delivery): close PLU-41 after merge
- 2026-09-13 | 📝 docs(delivery): close PLU-40 after merge
- 2026-09-13 | 📝 docs(delivery): close PLU-39 after merge

- 2026-09-13 | 📝 docs(delivery): record PLU-39 reviews

- 2026-09-13 | 📝 docs(delivery): record PLU-39 push
- 2026-09-13 | 📝 docs(delivery): record PLU-38 draft PR

- 2026-09-10 | 📝 docs(delivery): close PLU-37 after merge

- 2026-09-08 | 📝 docs(delivery): close PLU-33 after merge
- 2026-09-08 | 📝 docs(delivery): close PLU-32 after merge
- 2026-08-30 | 📝 docs(delivery): close PLU-31 after merge
- 2026-08-29 | 📝 docs(delivery): close PLU-30 after merge
- 2026-08-29 | 📝 docs(scope): defer stock confirmation to phase 12
- 2026-08-24 | 📝 docs(delivery): close PLU-29 after merge
- 2026-08-24 | 📝 docs(delivery): record PLU-29 review handoff

### Tests

- 2026-12-23 | ✅ test(swiftdata): control store release ordering

- 2026-12-23 | ✅ test(counter): exercise checkout and recovery across sessions

- 2026-12-23 | ✅ test(swiftdata): verify store release before reopening

- 2026-09-29 | ✅ test(services): verify CRUD sync and recovery
  Covers exact commercial snapshots, causal ACK, conflicts, tombstones and durable offline recovery.

- 2026-09-29 | ✅ test(products): verify CRUD sync and recovery
  Covers causal commands, conflicts, tombstones and durable retry across two store reopenings.
- 2026-08-29 | ✅ test(suite): remove low-value tests

### Changed

- 2026-09-08 | 🔧 chore(swift): remove redundant annotations and wrapping
- 2026-08-24 | 📦 build(config): limit iPhone to portrait while preserving adaptive iPad orientations
- 2026-08-24 | ♿ fix(clients): present loading failures without moving accessibility focus
- 2026-08-23 | ♿ fix(auth): apply semantic status inks for accessible text contrast
- 2026-08-23 | 💄 style(auth): unify native primary actions as large capsule buttons
- 2026-08-23 | ♿ fix(auth): coordinate Login focus and biometric announcements with native accessibility
- 2026-08-23 | ♿ fix(auth): add field labels, password reveal semantics, and adaptive localized Session actions
- 2026-08-02 | 💄 style(swift): complete signature normalization
- 2026-08-02 | 💄 style(swift): normalize source formatting
- 2026-07-30 | ♻️ refactor(sync): share pure retry scheduling
- 2026-07-25 | ♻️ refactor(app): clarify isolation boundaries
- 2026-07-24 | ♻️ refactor(data): move stateless Clients mapping onto Data-owned types
- 2026-07-24 | ♻️ refactor(swift): replace case-less enum namespaces with semantic APIs
- 2026-07-23 | ♻️ refactor(swift): simplify protocol conformances
- 2026-07-23 | ♻️ refactor(domain): name draft client construction

### Added

- 2026-09-08 | ✨ feat(clients): implement phase 08.3 list, search and client form screens; accessibility validation remains partial
- 2026-09-08 | ✨ feat(clients): coordinate client list and form state
- 2026-09-08 | ✨ feat(clients): add client CRUD and local search
- 2026-08-29 | ✨ feat(navigation): add adaptive authenticated app shell
- 2026-08-29 | ✨ feat(navigation): add typed app-shell selection state
- 2026-08-24 | ✨ feat(auth): add develop-only root error fixtures
- 2026-08-24 | ✨ feat(ui): add reusable loading and unavailable state views
- 2026-08-23 | ✨ feat(auth): add reusable auth controls
- 2026-08-21 | ✨ feat(clients): add develop-only error fixture
- 2026-08-21 | ✨ feat(auth): add develop-only auth fixture
- 2026-08-21 | ✨ feat(design-system): add semantic color tokens
- 2026-08-02 | ✨ feat(auth): compose protected application root
- 2026-08-01 | ✨ feat(auth): add authentication screens
- 2026-08-01 | ✨ feat(auth): add authentication presentation models
- 2026-08-01 | ✨ feat(auth): add local biometric session unlock
- 2026-07-31 | ✨ feat(auth): add Firebase authentication adapter
- 2026-07-31 | ✨ feat(auth): add authentication Data seam
- 2026-07-30 | ✨ feat(auth): define authentication Domain contracts
- 2026-07-30 | ✨ feat(data): adopt the versioned SwiftData baseline
- 2026-07-30 | ✨ feat(data): add Sales sync vertical
- 2026-07-30 | ✨ feat(data): add Services sync vertical
- 2026-07-27 | ✨ feat(data): add Products sync vertical
- 2026-07-26 | ✨ feat(data): add durable sync retry scheduling
- 2026-07-26 | ✨ feat(data): add durable tombstones and incremental cursor
- 2026-07-26 | ✨ feat(data): add causal sync and scoped rules
- 2026-07-25 | ✨ feat(data): add local-first Clients repository
- 2026-07-24 | ✨ feat(data): add Firestore client adapter
- 2026-07-24 | ✨ feat(data): define Clients remote contract
- 2026-07-24 | ✨ feat(data): isolate Clients persistence with a model actor
- 2026-07-24 | ✨ feat(data): add local Clients persistence and shared previews
- 2026-07-24 | ✨ feat(data): add the Clients DTO conversion boundary
- 2026-07-23 | ✨ feat(domain): define feature repository contracts
- 2026-07-23 | ✨ feat(domain): model appointment lifecycle
- 2026-07-23 | ✨ feat(domain): model billing document sequences
- 2026-07-23 | ✨ feat(domain): add stock warning policy
- 2026-07-23 | ✨ feat(domain): add deterministic sale calculator
- 2026-07-23 | ✨ feat(domain): model sale lifecycle
- 2026-07-22 | ✨ feat(domain): model client and catalog entities
- 2026-07-22 | ✨ feat(domain): add foundational value types
- 2026-07-22 | ✨ feat(clients): add observable client list
- 2026-07-22 | ✨ feat(architecture): add client DI vertical

### Documentation

- 2026-08-24 | 📝 docs(architecture): record the accepted iPhone orientation exception
- 2026-08-23 | 📝 docs(delivery): close PLU-28 after merge
- 2026-08-23 | 📝 docs(delivery): record PLU-28 review handoff
- 2026-08-11 | 📝 docs(governance): streamline project rules
- 2026-08-02 | 📝 docs(delivery): record formatting pull request
- 2026-08-02 | 📝 docs(delivery): record phase six integration
- 2026-08-02 | 📝 docs(delivery): record auth root checkpoint
- 2026-08-01 | 📝 docs(delivery): record auth screens checkpoint
- 2026-08-01 | 📝 docs(delivery): record auth presentation checkpoint
- 2026-08-01 | 📝 docs(delivery): reconcile biometric delivery
- 2026-08-01 | 📝 docs(governance): define Swift signature formatting
- 2026-08-01 | 📝 docs(delivery): record biometric unlock checkpoint
- 2026-07-31 | 📝 docs(delivery): record Firebase auth checkpoint
- 2026-07-31 | 📝 docs(delivery): record auth Data checkpoint
- 2026-07-30 | 📝 docs(delivery): record authentication checkpoint
- 2026-07-30 | 📝 docs(code): backfill semantic DocC coverage
- 2026-07-30 | 📝 docs(delivery): record phase five integration
- 2026-07-30 | 📝 docs(delivery): record Sales checkpoint
- 2026-07-30 | 📝 docs(delivery): record Services checkpoint
- 2026-07-27 | 📝 docs(delivery): record Products checkpoint
- 2026-07-26 | 📝 docs(progress): record published phase 05.8
- 2026-07-25 | 📝 docs(delivery): record phase 05.6 delivery
- 2026-07-24 | 📝 docs(delivery): record phase 05.5 delivery
- 2026-07-24 | 📝 docs(delivery): record phase 05.4 delivery
- 2026-07-24 | 📝 docs(delivery): record phase 05.3 delivery
- 2026-07-24 | 📝 docs(progress): record phase 05.3 closure
- 2026-07-24 | 📝 docs(progress): record phase 05.2 delivery
- 2026-07-23 | 📝 docs(governance): split review gates
- 2026-07-23 | 📝 docs(delivery): record phase four integration
- 2026-07-23 | 📝 docs(governance): enforce modern Swift review gates
- 2026-07-23 | 📝 docs(domain): add semantic DocC coverage
- 2026-07-23 | 📝 docs(roadmap): plan local MVP assistant and post-MVP Luna
- 2026-07-22 | 📝 docs(delivery): record phase three integration
- 2026-07-22 | 📝 docs(architecture): close phase three
- 2026-07-22 | 📝 docs(architecture): define Store extraction
- 2026-07-14 | 📝 docs(design): define brand and workday navigation

### Maintenance

- 2026-09-08 | 🔧 chore(localization): remove unused welcome key
- 2026-07-24 | 📦 build(config): add develop app variant
- 2026-07-22 | 📦 build(bootstrap): complete project foundations
- 2026-07-15 | 📦 build(bootstrap): add localization and Firebase
- 2026-07-15 | 📦 build(bootstrap): align Swift test settings
- 2026-07-15 | 📦 build(bootstrap): complete baseline gates
- 2026-07-14 | 📦 build(bootstrap): configure Firebase setup
- 2026-07-13 | 🔧 chore(repository): bootstrap project

### Delivery evidence

- 2026-09-09 | 📝 docs(clients): record phase 08.3 publication
