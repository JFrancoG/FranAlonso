#if FRANALONSO_AUTH_FIXTURE
import Foundation
import SwiftData

/// Adds validated synthetic commercial services after the demo product seed.
struct DevelopDemoServiceScenario {
    @MainActor
    static func seed(in container: ModelContainer, practice: Bool = false) throws {
        let context = ModelContext(container)
        let source = ServiceLocalDataSource()
        let productID = DevelopDemoProductScenario.primaryProductID
        let services: [(name: String, cents: Int, product: ProductID?)] = practice
            ? [
                ("Corte", 2420, nil),
                ("Champú Brisa 250 ml", 1550, productID),
                ("Mechas", 4500, nil),
                ("Baño de brillo", 2500, nil)
            ]
            : [("Corte y peinado DEMO", 3500, nil), ("Champú DEMO venta", 2000, productID)]
        for (index, service) in services.enumerated() {
            let suffix = UInt8(index + 1)
            _ = try source.createService(
                id: ServiceID(rawValue: UUID(uuid: (10, 5, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, suffix))),
                profile: ServiceProfile(
                    name: service.name,
                    type: service.product == nil ? .professional : .product,
                    linkedProductID: service.product,
                    price: Money(amount: Decimal(service.cents) / 100, currency: .eur),
                    taxRate: TaxRate(percentage: 21),
                    discount: nil
                ),
                operationID: UUID(uuid: (10, 5, 0, 0, 0, 0, 64, 0, 144, 0, 0, 0, 0, 0, 0, suffix)),
                in: context
            )
        }
    }
}
#endif
