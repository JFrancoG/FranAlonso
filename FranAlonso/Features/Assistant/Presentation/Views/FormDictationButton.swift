import SwiftUI

struct FormDictationButton: View {
    let target: any FormDictationTarget
    @Environment(\.appDependencies) private var dependencies
    @Environment(\.locale) private var locale
    @AccessibilityFocusState private var focused: Bool
    @State private var session: FormDictationViewModel?

    var body: some View {
        if let capabilities = dependencies.formDictation, let context = target.dictationContext {
            Button {
                session = FormDictationViewModel(
                    target: target,
                    context: context,
                    capabilities: capabilities,
                    locale: locale
                )
            } label: {
                Label {
                    Text(.dictationOpen)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "mic")
                        .accessibilityHidden(true)
                }
                .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityFocused($focused)
            .padding(.horizontal)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(.bar)
            .sheet(item: $session, onDismiss: { focused = true }) { model in
                FormDictationScreen(viewModel: model)
                    .id(model.id)
            }
        }
    }
}

#Preview("Dictate", traits: .modifier(FormDictationPreview())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    let id = UUID(uuid: (20, 3, 1, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, 2))
    FormDictationButton(target: dependencies.makeProductForm(
        .init(id: id, productID: ProductID(rawValue: id), mode: .create)
    ))
}
