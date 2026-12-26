import SwiftUI

struct BillingSelectionContent<Repository: BillingDocumentReservationRepository>: View {
    let viewModel: BillingViewModel<Repository>
    let focusedField: FocusState<BillingFiscalField?>.Binding
    let accessibleField: AccessibilityFocusState<BillingFiscalField?>.Binding
    let closureIsFocused: AccessibilityFocusState<Bool>.Binding

    var body: some View {
        Form {
            if viewModel.isDemonstration {
                Section {
                    Text("billing.demo.pdf.mark")
                        .font(.headline)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
            }
            if let request = viewModel.request {
                BillingPreparedContent(request: request, message: viewModel.preparedMessage)
                if viewModel.requiresPersistence {
                    BillingDocumentProgressView(viewModel: viewModel, closureIsFocused: closureIsFocused)
                }
            } else {
                if viewModel.isWorking || viewModel.recoveryFailed || viewModel.requiresDocumentSelection {
                    BillingDocumentProgressView(viewModel: viewModel, closureIsFocused: closureIsFocused)
                } else if viewModel.showsPreparationFailure {
                    Section {
                        Text("billing.document.error.title")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        Text(viewModel.progressMessage)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Section {
                    Text(viewModel.selectionInstructions)
                        .fixedSize(horizontal: false, vertical: true)
                    if viewModel.isEditing {
                        Text(.billingSelectionTicketNotice)
                            .font(.callout)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Picker("billing.selection.kind", selection: selection) {
                        Text(BillingDocumentKind.ticket.localizedTitle)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minHeight: 44)
                            .tag(BillingDocumentKind.ticket)
                        Text(BillingDocumentKind.invoice.localizedTitle)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(minHeight: 44)
                            .tag(BillingDocumentKind.invoice)
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                    .disabled(!viewModel.canSelectKind)
                } header: {
                    Text("billing.selection.kind")
                        .foregroundStyle(.textPrimary)
                        .textCase(nil)
                        .accessibilityAddTraits(.isHeader)
                }
                if viewModel.requiresDocumentSelection {
                    Section {
                        Button {
                            viewModel.requestSelectedDocumentRecovery()
                        } label: {
                            Text("billing.document.recover.selected")
                                .frame(minHeight: 44)
                        }
                        .disabled(!viewModel.canSelectKind)
                    }
                } else {
                    if viewModel.selectedKind == .invoice {
                        BillingFiscalFields(
                            viewModel: viewModel,
                            focusedField: focusedField,
                            accessibleField: accessibleField
                        )
                    } else {
                        Section {
                            Text("billing.selection.ticket.message")
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if viewModel.formIssue == .unavailable {
                        Section {
                            Text("billing.selection.unavailable.title")
                                .font(.headline)
                                .accessibilityAddTraits(.isHeader)
                            Text(viewModel.unavailableMessage)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Section {
                        Button {
                            viewModel.requestPreparation()
                        } label: {
                            Text(viewModel.prepareTitle)
                                .frame(minHeight: 44)
                        }
                        .disabled(!viewModel.isEditing)
                    }
                }
            }
        }
    }

    private var selection: Binding<BillingDocumentKind> {
        Binding { viewModel.selectedKind } set: {
            viewModel.selectKind($0)
        }
    }
}

#Preview("Selection", traits: .modifier(BillingPreviewModifier())) {
    @Previewable @FocusState var focusedField: BillingFiscalField?
    @Previewable @AccessibilityFocusState var accessibleField: BillingFiscalField?
    @Previewable @AccessibilityFocusState var closureIsFocused: Bool
    BillingSelectionContent(
        viewModel: BillingPreviewFixtures.model(kind: .ticket),
        focusedField: $focusedField,
        accessibleField: $accessibleField,
        closureIsFocused: $closureIsFocused
    )
}
