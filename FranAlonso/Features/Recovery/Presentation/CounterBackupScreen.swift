#if FRANALONSO_AUTH_FIXTURE
import Accessibility
import SwiftUI
import UniformTypeIdentifiers

struct CounterBackupScreen: View {
    let model: CounterBackupViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var statusFocused: Bool
    @AccessibilityFocusState private var confirmationFocused: Bool
    @AccessibilityFocusState private var updateFocused: Bool
    @AccessibilityFocusState private var transferFocused: CounterTransferViewModel.Step?
    @AccessibilityFocusState private var failureFocused: UUID?
    @FocusState private var editingReference: Bool
    @AccessibilityFocusState private var exportFocused: Bool
    @AccessibilityFocusState private var recordResultFocused: Bool
    @AccessibilityFocusState private var recordsFocused: Bool
    @AccessibilityFocusState private var saveProofFocused: Bool
    @AccessibilityFocusState private var compareFocused: Bool
    @AccessibilityFocusState private var lookupFocused: Bool
    @AccessibilityFocusState private var importFocused: Bool
    @AccessibilityFocusState private var automaticFocused: Bool
    @AccessibilityFocusState private var setupFocused: Bool

    @AccessibilityFocusState private var practiceFocus: CounterInventoryPracticeViewModel.State?
    @AccessibilityFocusState private var entryErrorFocus: UUID?
    @FocusState private var editingUnits: Bool
    @State private var confirmsDiscard = false
    @AccessibilityFocusState private var rescueFocus: CounterBackupRescueViewModel.Step?
    @AccessibilityFocusState private var rescueErrorFocus: UUID?
    @AccessibilityFocusState private var rescueStartFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
                panel(reader)
                    .onChange(of: model.transfer?.step) {
                        if let step = model.transfer?.step {
                            guard model.transfer?.failure == nil else { return }
                            reader.scrollTo(step, anchor: .top)
                            transferFocused = step
                        } else if model.status != .denied {
                            switch model.origin {
                            case .resume:
                                break
                            case .checkedLookup:
                                reader.scrollTo("compare")
                                compareFocused = true
                            case .proofExport:
                                if model.automatic?.proofExport != nil {
                                    reader.scrollTo("saveProof")
                                    saveProofFocused = true
                                } else {
                                    reader.scrollTo("automatic", anchor: .top)
                                    automaticFocused = true
                                }
                            case .lookup:
                                reader.scrollTo("lookup")
                                lookupFocused = true
                            case .export:
                                reader.scrollTo("export")
                                exportFocused = true
                            case .files:
                                reader.scrollTo("import")
                                importFocused = true
                            }
                        }
                    }
                    .onChange(of: model.transfer?.failureID) {
                        if let id = model.transfer?.failureID {
                            reader.scrollTo(id, anchor: .top)
                            failureFocused = id
                        }
                    }
                    .onChange(of: model.confirmsReplacement) {
                        if model.confirmsReplacement {
                            reader.scrollTo("confirmation", anchor: .top)
                            confirmationFocused = true
                        } else if !model.isBusy {
                            reader.scrollTo("update", anchor: .bottom)
                            updateFocused = true
                        }
                    }
                    .onChange(of: model.status) {
                        if model.isBusy {
                            if var title = statusTitle {
                                title.locale = locale
                                AccessibilityNotification.Announcement(String(localized: title)).post()
                            }
                        } else if statusTitle != nil {
                            reader.scrollTo("result", anchor: .top)
                            statusFocused = true
                        }
                    }
            }
            .navigationTitle(Text(model.inventory == nil ? LocalizedStringResource.recoveryTitle : .practiceTitle))
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                action(model.inventory == nil ? .recoveryClose : .practiceLeave) {
                    if model.inventory == nil {
                        dismiss()
                    } else {
                        confirmsDiscard = true
                    }
                }
                .frame(maxWidth: 560)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(.background)
            }
        }
        .interactiveDismissDisabled(model.inventory != nil)
        .alert(Text(.practiceQuestion), isPresented: $confirmsDiscard) {
            Button(role: .cancel) { } label: { Text(.practiceStay) }
            Button(role: .destructive, action: model.discardInventory) { Text(.practiceDiscard) }
        } message: {
            Text(.practiceWarning)
        }
        .onChange(of: model.waitNotice) {
            guard model.takeWaitAnnouncement() else { return }
            announce(.automaticWaitAdvice)
        }
        .onChange(of: model.uploadNotice, initial: true) {
            guard let upload = model.takeUploadAnnouncement() else { return }
            if let record = upload.recordUpload {
                announce(uploadMessage(upload.state), keyMessage(upload.keyState), recordMessage(record))
            } else {
                announce(uploadMessage(upload.state), keyMessage(upload.keyState))
            }
        }
        .task(id: model.requestID) {
            await model.perform()
        }
        .onDisappear {
            model.cancelWork()
        }
    }

    private func panel(_ reader: ScrollViewProxy) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: model.status == .idle ? 12 : 20) {
                if let transfer = model.transfer {
                    transferPanel(transfer)
                } else if let automatic = model.automatic, let rescue = automatic.rescue {
                    rescuePanel(rescue, automatic: automatic)
                } else if let inventory = model.inventory {
                    inventoryPanel(inventory)
                } else if model.confirmsReplacement {
                    confirmation
                } else if let auto = model.automatic, auto.configuring {
                    automation(auto)
                } else {
                    overview
                }
            }
            .foregroundStyle(.textPrimary)
            .frame(maxWidth: 560, alignment: .leading)
            .padding()
            .frame(maxWidth: .infinity)
        }
        .onChange(of: model.automatic?.rescue?.step) { _, step in
            if let step {
                reader.scrollTo(step, anchor: .top)
                rescueFocus = step
            } else if model.inventory?.canRescue == true || model.inventory?.offersRelocation == true {
                reader.scrollTo("rescueStart")
                rescueStartFocused = true
            }
        }
        .onChange(of: model.automatic?.rescue?.failureID) {
            guard let id = model.automatic?.rescue?.failureID else { return }
            reader.scrollTo(id, anchor: .top)
            rescueErrorFocus = id
        }
        .onChange(of: model.inventory?.entryError) {
            guard let id = model.inventory?.entryError else { return }
            reader.scrollTo(id, anchor: .top)
            entryErrorFocus = id
        }
        .onChange(of: model.inventory?.state) { previous, state in
            guard model.transfer == nil, !confirmsDiscard else { return }
            if let state {
                reader.scrollTo(state, anchor: .top)
                practiceFocus = state
            } else if previous != nil, model.status != .denied {
                reader.scrollTo("setup")
                setupFocused = true
            }
        }
        .onChange(of: model.automatic?.panelState) { previous, current in
            guard let current, model.transfer == nil, !model.confirmsReplacement, !model.isBusy else { return }
            if model.inventory == nil, current.showsNewRecord(after: previous) {
                reader.scrollTo("recordResult", anchor: .top)
                recordResultFocused = true
                return
            }
            guard model.inventory == nil, current.phase != previous?.phase, current.phase != .waiting,
                  !(previous?.phase == .waiting && current.phase == .active) else { return }
            if current.phase == .off {
                reader.scrollTo("setup")
                setupFocused = true
            } else {
                reader.scrollTo("automatic", anchor: .top)
                automaticFocused = true
            }
        }
        .onAppear {
            if let step = model.automatic?.rescue?.step {
                reader.scrollTo(step, anchor: .top)
                rescueFocus = step
            } else if let state = model.inventory?.state, model.transfer == nil {
                reader.scrollTo(state, anchor: .top)
                practiceFocus = state
            } else if let auto = model.automatic,
               auto.needsAttention || auto.phase == .active ||
               auto.phase == .checking || auto.phase == .waiting {
                reader.scrollTo("automatic", anchor: .top)
                automaticFocused = true
            }
        }
        .onChange(of: model.automatic?.recordState) { previous, state in
            guard model.automatic?.phase == .active, model.transfer == nil,
                  !model.confirmsReplacement, !model.isBusy else { return }
            if state == .off, previous != .off {
                reader.scrollTo("records")
                recordsFocused = true
                announce(.recordsStopped)
            }
        }
    }

    private func announce(_ resources: LocalizedStringResource...) {
        let messages = resources.map { resource in
            var message = resource
            message.locale = locale
            return String(localized: message)
        }
        var announcement = AttributedString(messages.joined(separator: " "))
        announcement.accessibilitySpeechAnnouncementPriority = .low
        AccessibilityNotification.Announcement(announcement).post()
    }

    @ViewBuilder
    private var confirmation: some View {
        Text(.recoveryConfirm)
            .font(.title2.bold())
            .accessibilityHeading(.h2)
            .accessibilityFocused($confirmationFocused)
            .id("confirmation")
        Text(.recoveryReplaceMessage)
            .fixedSize(horizontal: false, vertical: true)
        action(.recoveryCancel, role: .cancel, perform: model.cancelReplacement)
        action(.recoveryReplace, role: .destructive, perform: model.confirmReplacement)
    }

    @ViewBuilder
    private var overview: some View {
        Text(.recoveryScope)
            .fixedSize(horizontal: false, vertical: true)
        if let status = statusTitle {
            Text(status)
                .font(.title2.bold())
                .accessibilityHeading(.h2)
                .accessibilityFocused($statusFocused)
                .id("result")
        }
        if model.status == .failed, model.summary != nil {
            Text(.recoveryKept)
        }
        if model.isBusy {
            ProgressView()
                .accessibilityHidden(true)
        }
        if model.status != .denied {
            controls
            if let auto = model.automatic {
                Divider()
                automation(auto)
            }
        }
    }

    @ViewBuilder
    private var controls: some View {
        if let date = model.date {
            pointDate(.recoveryPoint, date)
        }
        if let report = model.recovered ?? model.summary {
            metrics(report)
        }
        if let report = model.recovered {
            balances(report)
            action(.recoveryBack, perform: model.reviewPoint)
        } else if !model.isBusy {
            if model.summary != nil {
                Text(.recoveryRestoreHint)
                action(.recoveryRestore, perform: model.requestRestoration)
                action(.transferExport, perform: model.startExport)
                    .accessibilityFocused($exportFocused)
                    .id("export")
                action(.recoveryReplace, perform: model.requestCreation)
                    .accessibilityFocused($updateFocused)
                    .id("update")
            } else {
                action(.recoveryCreate, perform: model.requestCreation)
            }
            if model.canCompare {
                action(.proofBegin, perform: model.startCheckedLookup)
                    .accessibilityFocused($compareFocused)
                    .id("compare")
            }
            if model.canLookup {
                action(.lookupBegin, perform: model.startLookup)
                    .accessibilityFocused($lookupFocused)
                    .id("lookup")
            }
            action(.transferImport, perform: model.startImport)
                .accessibilityFocused($importFocused)
                .id("import")
        }
        if let report = model.recovered ?? model.summary {
            CounterBackupBillingSummary(title: .recoveryLocalBilling, billing: report.billing)
        }
    }

    private func rescuePanel(
        _ rescue: CounterBackupRescueViewModel,
        automatic: CounterAutomaticBackupViewModel
    ) -> some View {
        @Bindable var rescue = rescue
        let title: LocalizedStringResource = switch rescue.step {
        case .copies: .rescueCopies
        case .keys: .rescueKeys
        case .records: .rescueRecords
        case .ready: rescue.relocating ? .relocateReady : .rescueReady
        }
        let advice: LocalizedStringResource = switch rescue.step {
        case .copies: rescue.relocating ? .relocateCopies : .rescueCopyAdvice
        case .keys: .rescueKeyAdvice
        case .records: .rescueRecordAdvice
        case .ready: rescue.relocating ? .relocateConfirmAdvice : .rescueConfirmAdvice
        }
        let button: LocalizedStringResource = switch rescue.step {
        case .copies: .rescuePickCopy
        case .keys: .rescuePickKey
        case .records: .rescuePickRecord
        case .ready: rescue.relocating ? .relocateConfirm : .rescueConfirm
        }
        return VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.title2.bold())
                .accessibilityHeading(.h1)
                .accessibilityFocused($rescueFocus, equals: rescue.step)
                .id(rescue.step)
            if let failure = rescue.failure, let id = rescue.failureID {
                Text(failure == .overlap ? LocalizedStringResource.rescueOverlap : .rescueUnavailable)
                    .font(.headline)
                    .accessibilityFocused($rescueErrorFocus, equals: id)
                    .id(id)
            }
            if rescue.failure == nil {
                Text(advice)
            }
            if rescue.requestID != nil {
                Text(.rescueChecking)
                    .font(.headline)
            } else if rescue.step == .ready {
                if rescue.relocating, let inventory = model.inventory {
                    reference(.relocateOriginal, inventory.reference)
                } else if let item = model.inventory?.lastChange {
                    product(item, quantity: .practiceRemaining)
                }
                action(button, perform: automatic.confirmRescue)
            } else {
                action(button, perform: rescue.choose)
            }
            action(.rescueBack, role: .cancel, perform: automatic.cancelRescue)
            if rescue.failure != nil {
                Text(advice)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .fileImporter(
            isPresented: $rescue.showsPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false,
            onCompletion: { rescue.selected($0) },
            onCancellation: { rescue.cancelPicker() }
        )
        .task(id: rescue.requestID) {
            guard rescue.requestID != nil else { return }
            announce(.rescueChecking)
            await automatic.performRescueSelection()
        }
    }

    private func practiceTitle(_ state: CounterInventoryPracticeViewModel.State) -> LocalizedStringResource {
        switch state {
        case .opening where model.automatic?.relocation == .preparing: .relocatePreparing
        case .opening: .practiceOpening
        case .ready where model.automatic?.relocation == .copied:
            model.automatic?.recordState == .verified ? .relocateCopied : .relocatePartial
        case .ready: .practiceReady
        case .entering: .practiceEntering
        case .reviewing: .practiceReviewing
        case .confirming: .practiceConfirming
        case .pending: .practicePending
        case .saved:
            switch model.automatic?.recordState {
            case .verified: .rescueSaved
            case .overlap, .conflict, .unavailable: .rescueRecordIssue
            default: .practiceSaved
            }
        case .paused where model.automatic?.relocation == .preparing: .relocateFailed
        case .paused: model.inventory?.changePending == true ? .automaticPause : .practicePaused
        case .rejected: .practiceRejected
        case .denied: .recoveryDenied
        }
    }

    @ViewBuilder
    private func relocationControls(
        _ work: CounterInventoryPracticeViewModel,
        auto: CounterAutomaticBackupViewModel
    ) -> some View {
        if work.offersRelocation {
            let retry = auto.relocation == .preparing
            if retry {
                if let reason = auto.pauseReason {
                    Text(pauseMessage(reason))
                        .font(.headline)
                }
                action(.relocateRetry, perform: auto.retry)
            } else {
                Text(.relocateAdvice)
            }
            action(retry ? .relocateAnother : .relocateBegin, perform: work.beginRelocation)
                .disabled(!work.canRelocate)
                .accessibilityFocused($rescueStartFocused)
                .id("rescueStart")
            if retry {
                Text(.relocateRetryAdvice)
            }
        } else if work.state == .ready, auto.relocation == .copied, let receipt = auto.receipt {
            reference(.relocateNewCode, receipt.reference)
            if auto.recordState == .verified {
                Text(.relocateSavedAdvice)
            } else if auto.recordAttention {
                recordProblem(auto)
            }
        }
    }

    @ViewBuilder
    private func inventoryPanel(_ work: CounterInventoryPracticeViewModel) -> some View {
        Text(practiceTitle(work.state))
            .font(.title2.bold())
            .accessibilityHeading(.h1)
            .accessibilityFocused($practiceFocus, equals: work.state)
            .id(work.state)
        if work.state == .entering || work.state == .rejected, let item = work.selected {
            product(item, quantity: .practiceCurrent)
            entryForm(work)
        } else if work.state == .reviewing, let item = work.selected,
                  let units = work.entryUnits, let remaining = work.remaining {
            product(item, quantity: .practiceCurrent)
            metric(.practiceEntryUnits, units)
            metric(.practiceEntryTotal, remaining)
            action(.practiceEntryEdit, perform: work.editEntry)
            action(.practiceEntryCancel, role: .cancel, perform: work.cancelSelection)
            action(.practiceEntryConfirm, perform: work.confirm)
                .disabled(!work.canConfirmEntry)
        } else if work.state == .confirming, let item = work.selected, let remaining = work.remaining {
            product(item, quantity: .practiceCurrent)
            metric(.practiceRemaining, remaining)
            action(.practiceKeep, role: .cancel, perform: work.cancelSelection)
            action(.practiceConfirm, perform: work.confirm)
                .disabled(!work.canConfirm)
        } else if work.state != .denied, let auto = model.automatic {
            if work.state != .rejected, let item = work.lastChange {
                product(item, quantity: .practiceRemaining)
            }
            relocationControls(work, auto: auto)
            if work.state == .paused && work.changePending {
                Text(.practiceUnsaved)
                    .font(.headline)
                if work.canRescue {
                    action(.automaticRetry, perform: auto.retry)
                    action(.rescueBegin, perform: work.beginRescue)
                        .accessibilityFocused($rescueStartFocused)
                        .id("rescueStart")
                }
            }
            if work.state == .ready || work.state == .saved || work.state == .rejected {
                Text(auto.recordState == .verified ? LocalizedStringResource.rescueInfo : .practiceInfo)
                if work.report.stock.isEmpty {
                    Text(.recoveryEmpty)
                }
                ForEach(work.report.stock) { item in
                    product(item, quantity: .practiceCurrent)
                    if work.availability(of: item) != .ambiguous {
                        action(.practiceReceive(item.name)) { work.beginEntry(item.id) }
                            .disabled(!work.canSelect)
                    }
                    switch work.availability(of: item) {
                    case .available:
                        action(.practiceFinish(item.name)) { work.select(item.id) }
                            .disabled(!work.canSelect)
                    case .empty: Text(.practiceUnavailable)
                    case .ambiguous: Text(.practiceAmbiguous)
                    }
                }
            }
            if auto.relocation != .preparing || auto.phase != .failed {
                automation(auto)
            }
            Text(.practiceOrigin)
                .font(.title3.bold())
                .accessibilityHeading(.h2)
            pointDate(.transferDate, work.date)
            reference(.transferReference, work.reference)
        }
    }

    private func entryForm(_ work: CounterInventoryPracticeViewModel) -> some View {
        @Bindable var work = work
        return VStack(alignment: .leading, spacing: 12) {
            if let error = work.entryError {
                Text(.practiceEntryError)
                    .font(.headline)
                    .accessibilityFocused($entryErrorFocus, equals: error)
                    .id(error)
            }
            Text(.practiceEntryUnits)
                .accessibilityHidden(true)
            TextField(text: $work.entryText) { EmptyView() }
                .textFieldStyle(.plain)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .keyboardType(.numberPad)
                .focused($editingUnits)
                .accessibilityLabel(.practiceEntryUnits)
                .accessibilityHint(.practiceEntryError, isEnabled: work.entryError != nil)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(.textPrimary)
                        .allowsHitTesting(false)
                }
                .contentShape(Rectangle())
                .onTapGesture { editingUnits = true }
                .onSubmit {
                    editingUnits = false
                    work.reviewEntry()
                }
            action(.practiceEntryReview) {
                editingUnits = false
                work.reviewEntry()
            }
            action(.practiceEntryCancel, role: .cancel, perform: work.cancelSelection)
        }
    }

    private func product(_ item: CounterBackupReport.Balance, quantity: LocalizedStringResource) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(verbatim: item.name)
                .font(.headline)
            metric(quantity, item.units)
        }
        .accessibilityElement(children: .combine)
    }

    private func automation(_ auto: CounterAutomaticBackupViewModel) -> some View {
        @Bindable var auto = auto
        return VStack(alignment: .leading, spacing: 14) {
            if model.inventory?.canRescue != true {
                Text(auto.recordAttention ? .recordsIssue : automaticTitle(auto.phase))
                    .font(.title2.bold())
                    .accessibilityHeading(.h2)
                    .accessibilityFocused($automaticFocused)
                    .id("automatic")
            }
            switch auto.phase {
            case .off:
                Text(.automaticIntro)
                action(.automaticBegin, perform: auto.start)
                    .accessibilityFocused($setupFocused)
                    .id("setup")
            case .copy:
                Text(.automaticCopyHint)
                action(.transferCopyFolder, perform: auto.choose)
                action(.recoveryCancel, role: .cancel, perform: auto.stop)
            case .key, .sameFolder:
                Text(.automaticKeyHint)
                action(.automaticActivate, perform: auto.choose)
                action(.recoveryCancel, role: .cancel, perform: auto.stop)
            case .active, .checking, .waiting:
                if auto.phase == .waiting {
                    Text(.automaticWaitAdvice)
                        .font(.headline)
                }
                if auto.recordAttention && !(auto.relocation == .copied && model.inventory?.state == .ready) {
                    recordProblem(auto)
                }
                if auto.phase == .active, let receipt = auto.receipt {
                    Text(uploadMessage(receipt.upload))
                        .font(.headline)
                    Text(keyMessage(receipt.keyUpload))
                        .font(.headline)
                    action(.automaticCheckNow, perform: auto.checkNow)
                        .disabled(!auto.canCheckNow)
                }
                if model.inventory == nil {
                    action(.automaticStop, perform: auto.stop)
                }
                verifiedCopy(auto)
                if auto.phase == .active {
                    Text(.automaticWarning)
                }
                Text(.automaticMode)
            case .failed:
                Text(pauseMessage(auto.pauseReason))
                    .font(.headline)
                if model.inventory?.canRescue != true {
                    action(.automaticRetry, perform: auto.retry)
                }
                if model.inventory == nil {
                    action(.automaticStop, perform: auto.stop)
                }
                verifiedCopy(auto)
            case .denied:
                Text(.recoveryDenied)
            }
            if let billing = auto.receipt?.billing {
                CounterBackupBillingSummary(title: .recoveryAutomaticBilling, billing: billing)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .fileImporter(
            isPresented: $auto.showsPicker,
            allowedContentTypes: [.folder],
            allowsMultipleSelection: false,
            onCompletion: { auto.selected($0) },
            onCancellation: { auto.cancelPicker() }
        )
    }

    @ViewBuilder
    private func verifiedCopy(_ auto: CounterAutomaticBackupViewModel) -> some View {
        if let last = auto.receipt, auto.relocation != .preparing {
            if let checkedAt = auto.checkedAt {
                pointDate(.automaticCheckedAt, checkedAt)
            }
            pointDate(.automaticVerified, last.date)
            reference(.transferReference, last.reference)
            if auto.proofExport != nil, !model.isBusy {
                action(.proofSave, perform: model.startProofExport)
                    .accessibilityFocused($saveProofFocused)
                    .id("saveProof")
                if let record = auto.recordUpload {
                    Text(recordMessage(record))
                        .font(.headline)
                        .accessibilityFocused($recordResultFocused)
                        .id("recordResult")
                    action(.recordsStop, perform: auto.stopRecords)
                        .disabled(!auto.canStopRecords)
                } else if auto.recordState == .off {
                    Text(.recordsAdvice)
                    action(.recordsBegin, perform: auto.chooseRecords)
                        .disabled(!auto.canChooseRecords)
                        .accessibilityFocused($recordsFocused)
                        .id("records")
                }
            }
        }
    }

    @ViewBuilder
    private func recordProblem(_ auto: CounterAutomaticBackupViewModel) -> some View {
        switch auto.recordState {
        case .conflict: Text(.recordsConflict)
        case .overlap: Text(.recordsOverlap)
        default: Text(.recordsUnavailable)
        }
        action(.recordsChange, perform: auto.chooseRecords)
            .disabled(!auto.canChooseRecords)
        action(.recordsStop, perform: auto.stopRecords)
            .disabled(!auto.canStopRecords)
    }

    private func pauseMessage(_ reason: CounterAutomaticBackupViewModel.PauseReason?) -> LocalizedStringResource {
        switch reason {
        case .conflict: .transferConflict
        case .download: .automaticDownloadFailure
        case .keyChanged: .automaticKeyChanged
        case .reconstruction: .automaticRebuildFailure
        case .resume: .resumeFailure
        case nil: model.inventory == nil ? .automaticFailure : .practiceFailure
        }
    }

    private func uploadMessage(_ upload: CounterBackupUpload) -> LocalizedStringResource {
        switch upload {
        case .unknown: .uploadUnknown
        case .pending: .uploadPending
        case .problem: .uploadProblem
        case .reported: .uploadReported
        }
    }

    private func recordMessage(_ upload: CounterBackupUpload) -> LocalizedStringResource {
        switch upload {
        case .unknown: .recordsVerified
        case .pending: .recordsUploadPending
        case .reported: .recordsUploadReported
        case .problem: .recordsUploadProblem
        }
    }

    private func keyMessage(_ upload: CounterBackupUpload) -> LocalizedStringResource {
        switch upload {
        case .unknown: .uploadKeyUnknown
        case .pending: .uploadKeyPending
        case .problem: .uploadKeyProblem
        case .reported: .uploadKeyReported
        }
    }

    private func automaticTitle(_ phase: CounterAutomaticBackupViewModel.Phase) -> LocalizedStringResource {
        switch phase {
        case .off: .automaticTitle
        case .copy: .automaticCopy
        case .key: .automaticKey
        case .sameFolder: .automaticSeparate
        case .waiting: .automaticWaiting
        case .checking: .automaticChecking
        case .active: .automaticActive
        case .failed, .denied: .automaticPause
        }
    }

    private func reference(_ label: LocalizedStringResource, _ code: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(.headline)
            Text(verbatim: code)
                .monospaced()
                .speechSpellsOutCharacters(true)
        }
        .accessibilityElement(children: .combine)
    }

    private func pointDate(_ title: LocalizedStringResource, _ date: Date) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.headline)
            Text(date, format: .dateTime.day().month().year().hour().minute().second())
        }
        .accessibilityElement(children: .combine)
    }

    private func metrics(_ report: CounterBackupReport) -> some View {
        VStack(spacing: 10) {
            metric(.recoveryProducts, report.stock.count)
            metric(.recoveryGroups, report.groups)
            metric(.recoveryServices, report.services)
            metric(.recoveryMovements, report.movements)
            metric(.recoverySales, report.sales)
        }
    }

    @ViewBuilder
    private func balances(_ report: CounterBackupReport) -> some View {
        Text(.recoveryInventory)
            .font(.title3.bold())
            .accessibilityHeading(.h2)
        if report.stock.isEmpty {
            Text(.recoveryEmpty)
        }
        ForEach(report.stock) { item in
            LabeledContent {
                Text(item.units, format: .number)
            } label: {
                Text(verbatim: item.name)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func metric(_ title: LocalizedStringResource, _ value: Int) -> some View {
        LabeledContent {
            Text(value, format: .number)
        } label: {
            Text(title)
        }
        .accessibilityElement(children: .combine)
    }

    private func transferPanel(_ model: CounterTransferViewModel) -> some View {
        @Bindable var model = model
        return VStack(alignment: .leading, spacing: 14) {
            Text(transferTitle(model.step))
                .font(.title2.bold())
                .accessibilityHeading(.h2)
                .accessibilityFocused($transferFocused, equals: model.step)
                .id(model.step)
            if model.requestID != nil {
                Text(.transferWorking)
                ProgressView().accessibilityHidden(true)
            } else {
                if let failure = model.failure, let id = model.failureID {
                    Text(transferFailure(failure, step: model.step))
                        .font(.headline)
                        .accessibilityFocused($failureFocused, equals: id)
                        .id(id)
                }
                transferControls(model)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .fileImporter(
            isPresented: $model.showsPicker,
            allowedContentTypes: model.selectsFolder ? [.folder] : [.data],
            allowsMultipleSelection: false,
            onCompletion: { model.selected($0) },
            onCancellation: { model.cancelPicker() }
        )
        .task(id: model.requestID) {
            if model.requestID != nil {
                var message = LocalizedStringResource.transferWorking
                message.locale = locale
                AccessibilityNotification.Announcement(String(localized: message)).post()
            }
            await model.perform()
        }
    }

    private func transferFailure(
        _ failure: CounterTransferViewModel.Failure,
        step: CounterTransferViewModel.Step
    ) -> LocalizedStringResource {
        if failure == .staleProof {
            return .proofStale
        }
        if step == .referenceEntry { return .folderCodeInvalid }
        if model.transfer?.usesReference == true, failure == .sameFolder { return .folderCodeSeparate }
        if step == .referenceKey {
            switch failure {
            case .download: return .proofKeyDownload
            case .conflict: return .proofKeyConflict
            default: return .folderCodeMissingKey
            }
        }
        if step == .referenceRecord {
            switch failure {
            case .download: return .lookupDownload
            case .conflict: return .transferConflict
            default: return .folderCodeMissingRecord
            }
        }
        if step == .keyFolder {
            switch failure {
            case .download: return .proofKeyDownload
            case .conflict: return .proofKeyConflict
            case .proofMismatch: return .proofKeyMismatch
            default: return .proofKeyMissing
            }
        }
        if failure == .proofMismatch {
            return step == .trustedKey ? .proofWrongKey : .proofWrongCopy
        }
        if step == .openProof {
            switch failure {
            case .download: return .proofDownload
            case .conflict: return .transferConflict
            case .changed: return .proofChanged
            default: return .proofReadFailure
            }
        }
        if step == .saveProof {
            switch failure {
            case .sameFolder: return .proofSameFolder
            case .conflict: return .transferConflict
            default: return .proofWriteFailure
            }
        }
        if failure == .changed {
            return step == .trustedKey ? .transferChangedKey : .transferChangedCopy
        }
        if failure == .conflict {
            switch step {
            case .trustedKey, .openKey: return .transferKeyConflict
            case .openCopy, .copyFile: return .transferCopyConflict
            default: return .transferConflict
            }
        }
        if failure == .download {
            switch step {
            case .trustedKey, .openKey: return .transferKeyDownload
            case .openCopy, .copyFile: return .transferCopyDownload
            case .copyFolder: return .lookupDownload
            default: return .transferDownloadFailure
            }
        }
        guard failure != .sameFolder else { return .transferSameFolder }
        switch step {
        case .copyFolder: return model.transfer?.usesReference == true ? .folderCodeMissingCopy : .lookupMissing
        case .copyFile: return .lookupFileFailure
        case .trustedKey: return .lookupInvalid
        case .saveCopy, .saveKey: return .transferWriteFailure
        default: return .transferReadFailure
        }
    }

    private func transferTitle(_ step: CounterTransferViewModel.Step) -> LocalizedStringResource {
        let checked = model.transfer?.requiresProof == true
        return switch step {
        case .saveProof: .proofExport
        case .proofSaved: .proofSaved
        case .referenceEntry: .folderCodeTitle
        case .referenceKey: .folderCodeKey
        case .referenceRecord: .folderCodeRecord
        case .openProof: .proofOpen
        case .saveCopy: .transferSaveCopy
        case .saveKey: .transferSaveKey
        case .saved: .transferSaved
        case .keyFolder: .proofKeyFolder
        case .trustedKey: checked ? .proofKey : .lookupKey
        case .copyFolder where model.transfer?.usesReference == true: .folderCodeCopy
        case .copyFolder: checked ? .proofLocate : .lookupFolder
        case .copyFile: checked ? .proofFile : .lookupFile
        case .openCopy: .transferOpenCopy
        case .openKey: .transferOpenKey
        case .review: model.isEarlierReview ? .transferEarlierReview : .transferReview
        case .denied: .recoveryDenied
        }
    }

    private func referenceForm(_ transfer: CounterTransferViewModel) -> some View {
        @Bindable var transfer = transfer
        return VStack(alignment: .leading, spacing: 12) {
            Text(.folderCodeLabel)
                .accessibilityHidden(true)
            TextField(text: $transfer.codeText) { EmptyView() }
                .textFieldStyle(.plain)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .keyboardType(.asciiCapable)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .focused($editingReference)
                .accessibilityLabel(.folderCodeLabel)
                .accessibilityHint(.folderCodeFormat)
                .speechSpellsOutCharacters(true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay {
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(.textPrimary)
                        .allowsHitTesting(false)
                }
                .contentShape(Rectangle())
                .onTapGesture { editingReference = true }
                .onSubmit {
                    editingReference = false
                    transfer.submitReference()
                }
            if transfer.failure == nil {
                Text(.folderCodeFormat)
            }
            Text(.folderCodeAdvice)
            action(.folderCodeStart) {
                editingReference = false
                transfer.submitReference()
            }
        }
    }

    @ViewBuilder
    private func transferControls(_ transfer: CounterTransferViewModel) -> some View {
        switch transfer.step {
        case .referenceEntry:
            referenceForm(transfer)
        case .referenceKey, .referenceRecord:
            if let code = transfer.reference {
                reference(.lookupReference, code)
            }
            let key = transfer.step == .referenceKey
            action(key ? .folderCodePickKey : .folderCodePickRecord, perform: transfer.choose)
            Text(.folderCodeFolders)
        case .openProof:
            if transfer.canUseReference {
                action(.folderCodeOption, perform: transfer.enterReference)
            }
            fileChoice(transfer, advice: .proofAdvice, title: .proofPick)
            if model.automatic?.phase == .off {
                Text(.resumeHint)
            }
        case .saveProof, .proofSaved:
            if transfer.step == .saveProof, let failure = transfer.failure, failure != .staleProof {
                action(.proofFolder, perform: transfer.choose)
            }
            if let receipt = transfer.proofReceipt {
                pointDate(.transferDate, receipt.date)
                reference(.transferReference, receipt.reference)
            }
            if transfer.step == .proofSaved {
                Text(.proofSavedAdvice)
            } else if transfer.failure != .staleProof {
                Text(.proofLocation)
                if transfer.failure == nil {
                    action(.proofFolder, perform: transfer.choose)
                }
                Text(.proofExportAdvice)
            }
        case .saveCopy:
            Text(.transferCopyAdvice)
            action(.transferCopyFolder, perform: transfer.choose)
        case .saveKey:
            fileChoice(transfer, advice: .transferKeyAdvice, title: .transferKeyFolder)
        case .trustedKey, .keyFolder:
            if transfer.requiresProof {
                let folder = transfer.step == .keyFolder
                if transfer.failure == nil {
                    Text(folder ? LocalizedStringResource.proofKeyAdvice : .lookupKeyAdvice)
                }
                action(folder ? .proofFindKey : .lookupSelectKey, perform: transfer.choose)
                action(folder ? .proofUseFile : .proofUseFolder, perform: transfer.switchKeyMode)
                if let code = transfer.reference {
                    reference(.transferReference, code)
                }
                if transfer.failure != nil {
                    Text(folder ? LocalizedStringResource.proofKeyAdvice : .lookupKeyAdvice)
                }
            } else {
                fileChoice(transfer, advice: .lookupKeyAdvice, title: .lookupSelectKey)
            }
        case .copyFolder:
            if transfer.canRetryFolder {
                action(.lookupRetry, perform: transfer.retryInFolder)
            }
            if transfer.failure != nil {
                action(transfer.failure == .conflict ? .lookupFind : .lookupAnother, perform: transfer.choose)
            }
            if transfer.failure == nil {
                action(.lookupFind, perform: transfer.choose)
            }
            if !transfer.usesReference {
                action(.lookupFileMode, perform: transfer.switchLookupMode)
            }
            if let code = transfer.reference {
                reference(.lookupReference, code)
            }
            Text(transfer.usesReference ? LocalizedStringResource.folderCodeFolders : .lookupFolderAdvice)
        case .copyFile:
            action(.transferCopyFile, perform: transfer.choose)
            action(.lookupFolderMode, perform: transfer.switchLookupMode)
            if let code = transfer.reference {
                reference(.lookupReference, code)
            }
            Text(.lookupFileAdvice)
        case .openCopy:
            fileChoice(transfer, advice: .transferOpenAdvice, title: .transferCopyFile)
        case .openKey:
            fileChoice(transfer, advice: .transferOpenKeyAdvice, title: .transferKeyFile)
        case .saved:
            Text(.transferSavedAdvice)
        case .review:
            if let review = transfer.review {
                if model.stoppedEarlierResume {
                    Text(.resumeSuperseded)
                        .font(.headline)
                }
                if model.resumeMismatch {
                    Text(model.canOpenInventory ? LocalizedStringResource.practiceDifferent : .resumeDifferent)
                        .font(.headline)
                } else if !model.canResumeCopies {
                    Text(model.isEarlierReview ? LocalizedStringResource.transferEarlierAdvice : .transferReviewAdvice)
                }
                if review.matchedProof {
                    Text(.proofMatch)
                        .font(.headline)
                }
                pointDate(.transferDate, review.date)
                if let code = review.reference {
                    reference(.automaticReview, code)
                    if !review.matchedProof {
                        Text(.automaticCompare)
                    }
                }
                if model.canResumeCopies {
                    Text(review.resumesRecords ? LocalizedStringResource.folderCodeResume : .resumeAdvice)
                    action(.resumeBegin, perform: model.resumeCopies)
                }
                if model.canOpenInventory {
                    Text(review.resumesRecords ? LocalizedStringResource.folderCodePractice : .practiceAdvice)
                    action(.practiceBegin, perform: model.openInventory)
                }
                CounterBackupBillingSummary(title: .recoveryExternalBilling, billing: review.report.billing)
                metrics(review.report)
                balances(review.report)
            }
        case .denied:
            EmptyView()
        }
        if transfer.isTerminal {
            action(.transferBack, perform: model.endTransfer)
        } else {
            action(.recoveryCancel, role: .cancel, perform: model.endTransfer)
        }
    }

    @ViewBuilder
    private func fileChoice(
        _ transfer: CounterTransferViewModel,
        advice: LocalizedStringResource,
        title: LocalizedStringResource
    ) -> some View {
        if transfer.failure != nil {
            action(title, perform: transfer.choose)
        }
        Text(advice)
        if let code = transfer.reference {
            reference(.transferReference, code)
        }
        if transfer.failure == nil {
            action(title, perform: transfer.choose)
        }
    }

    private func action(
        _ title: LocalizedStringResource,
        role: ButtonRole? = nil,
        perform: @escaping @MainActor () -> Void
    ) -> some View {
        Button(role: role) {
            perform()
        } label: {
            Text(title)
                .font(.headline)
                .foregroundStyle(.textPrimary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .padding(8)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(.textPrimary)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private var statusTitle: LocalizedStringResource? {
        switch model.status {
        case .idle: nil
        case .busy: .recoveryBusy
        case .ready: .recoveryReady
        case .recovering: .recoveryRecovering
        case .restored: .recoveryRestored
        case .failed: .recoveryFailed
        case .restoreFailed: .recoveryRestoreFailed
        case .denied: .recoveryDenied
        }
    }
}

#Preview("Initial", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle))
}

#Preview("Saved", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.ready))
}

#Preview("Recovered", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.restored))
}

#Preview("Failed", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.restoreFailed))
}

#Preview("Confirm", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(.ready)
    let _ = model.requestCreation()
    CounterBackupScreen(model: model)
}

#Preview("Export", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(.ready)
    let _ = model.startExport()
    CounterBackupScreen(model: model)
}

#Preview("Separate key", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(.saveKey { _ in throw CounterBackupFailure.invalid }))
}

#Preview("Open", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(.openCopy { _ in throw CounterBackupFailure.invalid }))
}

#Preview("Trusted key", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(.openKey(reference: "C7A426F8") { _ in
        throw CounterBackupFailure.invalid
    }))
}

#Preview("Saved files", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(.saved))
}

#Preview("External review", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(nil))
}

#Preview("Automatic folders", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .copy))
}

#Preview("Automatic key", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .key))
}

#Preview("Automatic verified", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .active))
}

#Preview("Automatic paused", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .failed))
}

#Preview("Automatic overlapping", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .sameFolder))
}

#Preview("Lookup key", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(.trustedKey { _ in throw CounterBackupFailure.invalid }))
}

#Preview("Lookup folder", traits: .modifier(CounterPreviewModifier())) {
    let action = CounterTransferAction.lookup(reference: "C7A426F8") { _ in throw CounterBackupFailure.invalid }
    CounterBackupScreen(model: .previewTransfer(action))
}

#Preview("Lookup unavailable", traits: .modifier(CounterPreviewModifier())) {
    let action = CounterTransferAction.lookup(reference: "C7A426F8") { _ in throw CounterBackupFailure.invalid }
    let model = CounterBackupViewModel.previewTransfer(action)
    let _ = model.transfer?.choose()
    let _ = model.transfer?.selected(.failure(CounterBackupFailure.invalid))
    CounterBackupScreen(model: model)
}

#Preview("Upload pending", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(
        .idle,
        automatic: .active,
        upload: .pending,
        keyUpload: .reported
    )
    CounterBackupScreen(model: model)
}

#Preview("Upload issue", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(
        .idle,
        automatic: .active,
        upload: .problem,
        keyUpload: .problem
    )
    CounterBackupScreen(model: model)
}

#Preview("Upload reported", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(
        .idle,
        automatic: .active,
        upload: .reported,
        keyUpload: .pending
    )
    CounterBackupScreen(model: model)
}

#Preview("Automatic download unavailable", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .failed, pauseReason: .download))
}

#Preview("Lookup download unavailable", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.download))
}

#Preview("Checking automatic backup", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .checking))
}

#Preview("Rebuild failed", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .failed, pauseReason: .reconstruction))
}

#Preview("Earlier external copy", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewEarlierReview())
}

#Preview("File download unavailable", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.download, step: .openCopy))
}

#Preview("Automatic download in progress", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .waiting))
}

#Preview("Automatic conflict", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .failed, pauseReason: .conflict))
}

#Preview("Folder conflict", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.conflict))
}

#Preview("File conflict", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.conflict, step: .openCopy))
}

#Preview("Nested key folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.sameFolder, step: .saveKey))
}

#Preview("Reselect changed backup", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.changed, step: .openCopy))
}

#Preview("Reselect changed key", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.changed, step: .trustedKey))
}

#Preview("Key changed during check", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .failed, pauseReason: .keyChanged))
}

#Preview("Key conflict", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.conflict, step: .trustedKey))
}

#Preview("Key download unavailable", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.download, step: .trustedKey))
}

#Preview("Lookup single file", traits: .modifier(CounterPreviewModifier())) {
    let action = CounterTransferAction.lookup(reference: "C7A426F8") { _ in throw CounterBackupFailure.invalid }
    let model = CounterBackupViewModel.previewTransfer(action)
    let _ = model.transfer?.switchLookupMode()
    CounterBackupScreen(model: model)
}

#Preview("Lookup wrong file", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.unavailable, step: .copyFile))
}

#Preview("Lookup file download", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.download, step: .copyFile))
}

#Preview("Lookup file conflict", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.conflict, step: .copyFile))
}

#Preview("Both files reported", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(
        .idle,
        automatic: .active,
        upload: .reported,
        keyUpload: .reported
    )
    CounterBackupScreen(model: model)
}

#Preview("Save backup record", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(.idle, automatic: .active)
    let _ = model.startProofExport()
    CounterBackupScreen(model: model)
}

#Preview("Choose backup record", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(.idle)
    let _ = model.startCheckedLookup()
    CounterBackupScreen(model: model)
}

#Preview("Different checkpoint", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.proofMismatch, step: .trustedKey))
}

#Preview("Different archive", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.proofMismatch))
}

#Preview("Record matched", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(nil, matchedProof: true))
}

#Preview("Record replaced", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.changed, step: .openProof))
}

#Preview("Record saved", traits: .modifier(CounterPreviewModifier())) {
    let receipt = CounterBackupReceipt(date: Date(timeIntervalSince1970: 1_790_640_000), reference: "C7A426F8")
    CounterBackupScreen(model: .previewTransfer(.proofSaved(receipt)))
}

#Preview("Different file", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.proofMismatch, step: .copyFile))
}

#Preview("Record needs a separate folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.sameFolder, step: .saveProof))
}

#Preview("Checkpoint changed during selection", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.staleProof, step: .saveProof))
}

#Preview("Automatic record verified", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .active, recordState: .verified))
}

#Preview("Record folder overlaps", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .active, recordState: .overlap))
}

#Preview("Automatic record conflict", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .active, recordState: .conflict))
}

#Preview("Automatic record unavailable", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .active, recordState: .unavailable))
}

#Preview("Record upload pending", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(
        .idle,
        automatic: .active,
        recordState: .verified,
        recordUpload: .pending
    )
    CounterBackupScreen(model: model)
}

#Preview("Record upload reported", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(
        .idle,
        automatic: .active,
        recordState: .verified,
        recordUpload: .reported
    )
    CounterBackupScreen(model: model)
}

#Preview("Record upload problem", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.preview(
        .idle,
        automatic: .active,
        recordState: .verified,
        recordUpload: .problem
    )
    CounterBackupScreen(model: model)
}

#Preview("Trusted key folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(nil, step: .keyFolder))
}

#Preview("Missing key in folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.unavailable, step: .keyFolder))
}

#Preview("Wrong key in folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.proofMismatch, step: .keyFolder))
}

#Preview("Key folder download", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.download, step: .keyFolder))
}

#Preview("Key folder conflict", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.conflict, step: .keyFolder))
}

#Preview("Key file for a record", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(nil, step: .trustedKey))
}

#Preview("Resume verified folders", traits: .modifier(CounterPreviewModifier())) {
    let model = CounterBackupViewModel.previewTransfer(nil, matchedProof: true, resumption: .ready {
        CounterBackupCheck { throw CounterBackupFailure.invalid }
    })
    CounterBackupScreen(model: model)
}

#Preview("Different local counter", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewTransfer(nil, matchedProof: true, resumption: .different))
}

#Preview("Resume blocked", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .preview(.idle, automatic: .failed, pauseReason: .resume))
}

#Preview("Newer review stops pending resume", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewNewerReview())
}

#Preview("Practice offer", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(nil))
}

#Preview("Practice ready", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.ready))
}

#Preview("Practice confirming", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.confirming))
}

#Preview("Practice saved", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.saved))
}

#Preview("Practice paused", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused))
}

#Preview("Practice pending", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.pending))
}

#Preview("Practice rejected", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.rejected))
}

#Preview("Practice opening", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.opening))
}

#Preview("Practice denied", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.denied))
}

#Preview("Rescue copies", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused, rescueStep: .copies, failure: nil))
}

#Preview("Rescue keys", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused, rescueStep: .keys, failure: nil))
}

#Preview("Rescue records", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused, rescueStep: .records, failure: nil))
}

#Preview("Rescue confirm", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused, rescueStep: .ready, failure: nil))
}

#Preview("Rescue separation", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused, rescueStep: .keys, failure: .overlap))
}

#Preview("Rescue missing", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused, rescueStep: .records, failure: .unavailable))
}

#Preview("Rescue verified", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.saved, recordState: .verified))
}

#Preview("Rescue record paused", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.saved, recordState: .unavailable))
}

#Preview("Practice with verified record", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.ready, recordState: .verified))
}

#Preview("Stock entry error", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.entering))
}

#Preview("Review stock entry", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.reviewing))
}

#Preview("Rejected stock entry", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewRejectedEntry())
}

#Preview("Automatic reference", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(nil, step: .referenceEntry))
}

#Preview("Invalid reference", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.unavailable, step: .referenceEntry))
}

#Preview("Automatic record folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(.proofMismatch, step: .referenceRecord))
}

#Preview("Resume three folders", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(nil, resumesRecords: true))
}

#Preview("Reference or file", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(nil, step: .openProof))
}

#Preview("Reference key folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewFileFailure(nil, step: .referenceKey))
}

#Preview("Independent backup option", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.ready, relocation: .original, recordState: .verified))
}

#Preview("Independent backup folder", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.ready, relocation: .original, rescueStep: .copies))
}

#Preview("Confirm independent backup", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.ready, relocation: .original, rescueStep: .ready))
}

#Preview("Independent backup paused", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.paused, relocation: .preparing, recordState: .pending))
}

#Preview("Independent backup verified", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.ready, relocation: .copied, recordState: .verified))
}

#Preview("Independent backup without record", traits: .modifier(CounterPreviewModifier())) {
    CounterBackupScreen(model: .previewInventory(.ready, relocation: .copied, recordState: .conflict))
}
#endif
