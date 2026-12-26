import Accessibility
import SwiftUI

struct ProductRow: View {
    let product: Product
    let offers: [Service]
    let observeQuantity: ObserveProductQuantityUseCase?
    let returnFocus: StockAdjustmentDestination?
    let onSelect: @MainActor () -> Void
    let onAdjust: @MainActor () -> Void
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var balance = ProductBalanceViewModel()
    @State private var request = UUID()
    @AccessibilityFocusState private var focusedAction: Action?

    private enum Action: Hashable {
        case edit, adjust
    }

    var body: some View {
        layout {
            Button(action: onSelect) {
                details
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(.productsListEditHint)
            .accessibilityFocused($focusedAction, equals: .edit)

            if balance.state == .failed {
                Button {
                    focusedAction = .edit
                    request = UUID()
                } label: {
                    Text(.productsListRetry)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minWidth: 44, minHeight: 44)
                }
                .buttonStyle(.bordered)
                .accessibilityLabel(Text(.productsListBalanceRetry(product.name)))
            }

            Button(action: onAdjust) {
                Label {
                    Text(.stockAdjustmentOpen)
                        .fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "plus.forwardslash.minus")
                        .accessibilityHidden(true)
                }
                .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel(Text(.productsListAdjust(product.name)))
            .accessibilityFocused($focusedAction, equals: .adjust)
        }
        .padding(.vertical, 6)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .task(id: request) {
            await balance.load(for: product.id, observe: observeQuantity)
        }
        .onChange(of: returnFocus) { _, destination in
            if destination?.productID == product.id {
                focusedAction = .adjust
            }
        }
        .onChange(of: balance.state) { _, state in
            if focusedAction == .edit, state == .failed {
                var message = LocalizedStringResource.productsListBalanceError
                message.locale = locale
                AccessibilityNotification.Announcement(String(localized: message)).post()
            }
        }
    }

    private var layout: AnyLayout {
        if typeSize.isAccessibilitySize || sizeClass == .compact || balance.state == .failed {
            AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
        } else {
            AnyLayout(HStackLayout(spacing: 16))
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(product.name)
                .font(.headline)
            if product.status == .inactive {
                Label {
                    Text(.productsStatusInactive)
                } icon: {
                    Image(systemName: "pause.circle")
                        .accessibilityHidden(true)
                }
                .font(.subheadline)
                .foregroundStyle(.textSecondary)
            }
            switch balance.state {
            case .loading:
                Text(.productsListBalanceLoading)
            case .loaded(let units):
                Text(.productsListBalance(units.formatted(.number.locale(locale))))
                    .monospacedDigit()
            case .failed:
                Text(.productsListBalanceError)
                    .foregroundStyle(.errorInk)
            }
            ForEach(offers) { service in
                let style = Decimal.FormatStyle.Currency(code: service.price.currency.rawValue, locale: locale)
                let price = Text(.productsListPrice(service.price.amount.formatted(style))).bold()
                if offers.count == 1, service.name == product.name {
                    price.font(.subheadline)
                } else {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 8) {
                            price
                            Text(service.name)
                        }
                        .fixedSize()
                        VStack(alignment: .leading, spacing: 4) {
                            price
                            Text(service.name)
                        }
                    }
                    .font(.subheadline)
                }
            }
        }
        .foregroundStyle(.textPrimary)
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview("Inactive", traits: .modifier(AppPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    List {
        ProductRow(
            product: ProductPreviewFixtures.standard.secondaryProduct,
            offers: [],
            observeQuantity: dependencies.observeProductQuantity,
            returnFocus: nil,
            onSelect: {},
            onAdjust: {}
        )
    }
}

#Preview("Long name", traits: .modifier(AppPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    List {
        ProductRow(
            product: ProductPreviewFixtures.standard.primaryProduct,
            offers: [ServicePreviewFixtures.standard.productService],
            observeQuantity: dependencies.observeProductQuantity,
            returnFocus: nil,
            onSelect: {},
            onAdjust: {}
        )
    }
}

#Preview("Matching service name", traits: .modifier(AppPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    let service = ServicePreviewFixtures.standard.productService
    let product = ProductPreviewFixtures.standard.primaryProduct
    List {
        ProductRow(
            product: Product(id: product.id, name: service.name, status: product.status),
            offers: [service],
            observeQuantity: dependencies.observeProductQuantity,
            returnFocus: nil,
            onSelect: {},
            onAdjust: {}
        )
    }
}

#Preview("Multiple prices", traits: .modifier(AppPreviewModifier())) {
    @Previewable @Environment(\.appDependencies) var dependencies
    let service = ServicePreviewFixtures.standard.productService
    let product = ProductPreviewFixtures.standard.primaryProduct
    List {
        ProductRow(
            product: Product(id: product.id, name: service.name, status: product.status),
            offers: [service, ServicePreviewFixtures.standard.sampleOffer],
            observeQuantity: dependencies.observeProductQuantity,
            returnFocus: nil,
            onSelect: {},
            onAdjust: {}
        )
    }
}

private extension ServicePreviewFixtures {
    var sampleOffer: Service {
        do {
            return try Service(
                id: Self.list250[0].id,
                name: "Muestra de cortesía",
                type: .product,
                linkedProductID: productService.linkedProductID,
                price: Money(amount: 0, currency: .eur),
                taxRate: productService.taxRate,
                discount: nil,
                status: .active
            )
        } catch {
            preconditionFailure("The sample offer must be a valid linked service")
        }
    }
}
