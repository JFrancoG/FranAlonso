import SwiftUI

struct FormDictationScreen: View {
    let viewModel: FormDictationViewModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            FormDictationContent(viewModel: viewModel) {
                if scenePhase == .active, viewModel.apply() {
                    dismiss()
                }
            }
            .navigationTitle(Text(.dictationTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        viewModel.discard()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(.dictationCancel)
                    .accessibilityShowsLargeContentViewer {
                        Text(.dictationCancel)
                    }
                }
            }
        }
        .task(id: viewModel.work) { [request = viewModel.work] in
            guard scenePhase == .active else {
                viewModel.interrupt()
                return
            }
            await viewModel.perform(request)
        }
        .task(id: viewModel.state) {
            await viewModel.monitor()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { viewModel.interrupt() }
        }
        .onDisappear {
            viewModel.discard()
        }
    }
}

#Preview("Before listening", traits: .modifier(FormDictationPreview())) {
    FormDictationScreen(viewModel: FormDictationPreview.model(.stock(ProductPreviewFixtures.standard.primaryProduct)))
}
