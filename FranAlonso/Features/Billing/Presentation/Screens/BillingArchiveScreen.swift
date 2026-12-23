import Accessibility
import SwiftUI

struct BillingArchiveScreen: View {
    let viewModel: BillingArchiveViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.scenePhase) private var scenePhase
    @State private var anchor = BillingMailAnchor()
    @FocusState private var editing: Bool
    @AccessibilityFocusState private var focus: Focus?

    private enum Focus: Hashable {
        case heading, address, mail, feedback
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let heading = viewModel.heading, let delivery = viewModel.delivery,
                       let document = delivery.document, let pdf = delivery.pdf {
                        Text(heading)
                            .font(.title2.bold())
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($focus, equals: .heading)
                        Text(verbatim: BillingArchiveViewModel.issueDate(document.issuedAt, locale: locale))
                        if viewModel.isVoided {
                            Text(.archiveVoided)
                                .font(.headline)
                        }
                        Text(viewModel.status)
                        if !delivery.isFinal, !viewModel.isDemonstration {
                            retry
                        }
                        if viewModel.canOfferEmail {
                            mail
                        }
                        feedback
                        Text("archive.pdf")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        BillingArchivePDFView(data: pdf, anchor: anchor)
                            .id(document.id)
                            .containerRelativeFrame(.vertical, count: 4, span: 3, spacing: 0)
                    } else if viewModel.isBusy {
                        LoadingStateView(label: .archiveReading)
                    } else {
                        feedback
                        if viewModel.feedback != .revoked {
                            retry
                        }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .privacySensitive()
            .navigationTitle(Text(.archiveTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        viewModel.close()
                        dismiss()
                    } label: {
                        Text("billing.selection.close")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                }
            }
        }
        .task(id: viewModel.operationID) { [token = viewModel.operationID] in
            await viewModel.perform(token, presenter: anchor.controller)
        }
        .onChange(of: viewModel.delivery?.id) { _, id in
            if id != nil { focus = .heading }
        }
        .onChange(of: viewModel.feedback) { _, value in
            guard let value else { return }
            if value == .invalidRecipient {
                editing = true
                focus = .address
                var message = value.message
                message.locale = locale
                AccessibilityNotification.Announcement(String(localized: message)).post()
            } else {
                focus = .feedback
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.close() }
        }
        .onDisappear {
            viewModel.close()
        }
    }

    private var retry: some View {
        Button(action: viewModel.retryRead) {
            Text(.archiveRefresh)
                .frame(minHeight: 44)
        }
        .buttonStyle(.bordered)
    }

    @ViewBuilder
    private var feedback: some View {
        if let message = viewModel.feedback?.message {
            Text(message)
                .font(.headline)
                .accessibilityFocused($focus, equals: .feedback)
        }
    }

    @ViewBuilder
    private var mail: some View {
        if viewModel.recipient == nil {
            Button {
                viewModel.beginEmail()
                editing = true
                focus = .address
            } label: {
                Label {
                    Text(.archiveMail)
                } icon: {
                    Image(systemName: "envelope")
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityFocused($focus, equals: .mail)
        } else if viewModel.isBusy {
            LoadingStateView(label: .archiveComposing)
        } else {
            Text(.archiveExplain)
            Text(.archiveAddress).font(.headline)
                .accessibilityHidden(true)
            TextField(text: Binding(
                get: { viewModel.recipient ?? "" },
                set: viewModel.editRecipient
            )) {
                Text(.archiveAddress)
            }
            .textFieldStyle(.roundedBorder)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .frame(minHeight: 44)
            .focused($editing)
            .accessibilityFocused($focus, equals: .address)
            Button {
                editing = false
                viewModel.requestMail()
            } label: {
                Text(.archiveNative)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .primaryActionStyle()
            Button {
                viewModel.cancelEmail()
                focus = .mail
            } label: {
                Text(.archiveCancel)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
        }
    }
}

#Preview("Stored invoice", traits: .modifier(BillingArchivePreview())) {
    @Previewable @Environment(\.archiveSample) var sample
    if let sample {
        BillingArchiveScreen(viewModel: sample.invoice)
    }
}

#Preview("Manual email", traits: .modifier(BillingArchivePreview())) {
    @Previewable @Environment(\.archiveSample) var sample
    if let sample {
        BillingArchiveScreen(viewModel: sample.email)
    }
}

#Preview("Upload pending", traits: .modifier(BillingArchivePreview())) {
    @Previewable @Environment(\.archiveSample) var sample
    if let sample {
        BillingArchiveScreen(viewModel: sample.pending)
    }
}

#Preview("Missing document", traits: .modifier(BillingArchivePreview())) {
    @Previewable @Environment(\.archiveSample) var sample
    if let sample {
        BillingArchiveScreen(viewModel: sample.missing)
    }
}
