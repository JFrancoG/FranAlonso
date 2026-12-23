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
    @AccessibilityFocusState private var failureFocused: Bool
    @AccessibilityFocusState private var exportFocused: Bool
    @AccessibilityFocusState private var importFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if let transfer = model.transfer {
                            transferPanel(transfer)
                        } else if model.confirmsReplacement {
                            confirmation
                        } else {
                            overview
                        }
                    }
                    .foregroundStyle(.textPrimary)
                    .frame(maxWidth: 560, alignment: .leading)
                    .padding()
                    .frame(maxWidth: .infinity)
                }
                .onChange(of: model.transfer?.step) {
                    if let step = model.transfer?.step {
                        reader.scrollTo(step, anchor: .top)
                        transferFocused = step
                    } else if model.status != .denied {
                        if model.lastTransferWasExport {
                            reader.scrollTo("export")
                            exportFocused = true
                        } else {
                            reader.scrollTo("import")
                            importFocused = true
                        }
                    }
                }
                .onChange(of: model.transfer?.failure) {
                    if model.transfer?.failure != nil {
                        reader.scrollTo("transferFailure", anchor: .top)
                        failureFocused = true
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
            .navigationTitle(Text(.recoveryTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Label {
                            Text(.recoveryClose)
                        } icon: {
                            Image(systemName: "xmark")
                        }
                        .frame(minWidth: 44, minHeight: 44)
                    }
                }
            }
        }
        .task(id: model.requestID) {
            await model.perform()
        }
        .onDisappear {
            model.cancelWork()
        }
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
            action(.transferImport, perform: model.startImport)
                .accessibilityFocused($importFocused)
                .id("import")
        }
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
            metric(.recoveryPayments, report.payments)
            metric(.recoveryDocuments, report.documents)
            metric(.recoveryPending, report.pending)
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
                if let failure = model.failure {
                    Text(failure == .sameFolder
                        ? LocalizedStringResource.transferSameFolder
                        : model.selectsFolder ? .transferWriteFailure : .transferReadFailure)
                        .font(.headline)
                        .accessibilityFocused($failureFocused)
                        .id("transferFailure")
                }
                transferControls(model)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .fileImporter(
            isPresented: $model.showsPicker,
            allowedContentTypes: model.selectsFolder ? [.folder] : [.data],
            allowsMultipleSelection: false,
            onCompletion: model.selected,
            onCancellation: model.cancelPicker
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

    private func transferTitle(_ step: CounterTransferViewModel.Step) -> LocalizedStringResource {
        switch step {
        case .saveCopy: .transferSaveCopy
        case .saveKey: .transferSaveKey
        case .saved: .transferSaved
        case .openCopy: .transferOpenCopy
        case .openKey: .transferOpenKey
        case .review: .transferReview
        case .denied: .recoveryDenied
        }
    }

    @ViewBuilder
    private func transferControls(_ transfer: CounterTransferViewModel) -> some View {
        switch transfer.step {
        case .saveCopy:
            Text(.transferCopyAdvice)
            action(.transferCopyFolder, perform: transfer.choose)
        case .saveKey:
            Text(.transferKeyAdvice)
            action(.transferKeyFolder, perform: transfer.choose)
        case .openCopy:
            Text(.transferOpenAdvice)
            action(.transferCopyFile, perform: transfer.choose)
        case .openKey:
            Text(.transferOpenKeyAdvice)
            if let reference = transfer.reference {
                VStack(alignment: .leading, spacing: 6) {
                    Text(.transferReference).font(.headline)
                    Text(verbatim: reference)
                        .monospaced()
                        .speechSpellsOutCharacters(true)
                }
                .accessibilityElement(children: .combine)
            }
            action(.transferKeyFile, perform: transfer.choose)
        case .saved:
            Text(.transferSavedAdvice)
        case .review:
            if let review = transfer.review {
                Text(.transferReviewAdvice)
                pointDate(.transferDate, review.date)
                metrics(review.report)
                balances(review.report)
            }
        case .denied:
            EmptyView()
        }
        if transfer.step == .review || transfer.step == .saved || transfer.step == .denied {
            action(.transferBack, perform: model.endTransfer)
        } else {
            action(.recoveryCancel, role: .cancel, perform: model.endTransfer)
        }
    }

    private func action(
        _ title: LocalizedStringResource,
        role: ButtonRole? = nil,
        perform: @escaping @MainActor () -> Void
    ) -> some View {
        Button(role: role, action: perform) {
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
#endif
