import SwiftUI

struct CatalogueSearchField: View {
    let title: LocalizedStringResource
    @Binding var query: String
    var showsFocusButton = true
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var width
    @FocusState private var isEditing: Bool
    @AccessibilityFocusState private var fieldFocused: Bool

    var body: some View {
        layout {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
            HStack(spacing: 4) {
                if showsFocusButton {
                    Button(action: focus) {
                        Image(systemName: "magnifyingglass")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .keyboardShortcut("f", modifiers: .command)
                    .accessibilityLabel(.catalogFocusSearch)
                }
                TextField(text: $query) { EmptyView() }
                    .textFieldStyle(.plain)
                    .padding(.leading, showsFocusButton ? 0 : 8)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .submitLabel(.search)
                    .focused($isEditing)
                    .onSubmit { isEditing = false }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                    .onTapGesture { isEditing = true }
                    .accessibilityLabel(Text(title))
                    .accessibilityFocused($fieldFocused)
                if !query.isEmpty {
                    Button {
                        query = ""
                        focus()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .frame(minWidth: 44, minHeight: 44)
                    }
                    .accessibilityLabel(.catalogClearSearch)
                }
            }
            .foregroundStyle(.textPrimary)
            .padding(.horizontal, 4)
            .background(.background, in: .rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(.textPrimary, lineWidth: isEditing ? 2 : 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.background)
    }

    private var layout: AnyLayout {
        if width == .compact || typeSize.isAccessibilitySize {
            AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
        } else {
            AnyLayout(HStackLayout(spacing: 12))
        }
    }

    private func focus() {
        isEditing = true
        fieldFocused = true
    }
}

#Preview("Category search", traits: .modifier(CounterPreviewModifier())) {
    @Previewable @State var query = "Color"
    CatalogueSearchField(title: .productsListSearchPrompt, query: $query)
}
