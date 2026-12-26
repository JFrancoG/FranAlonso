#if FRANALONSO_AUTH_FIXTURE
import Foundation
import SwiftData

/// Adds validated synthetic products before the isolated launch exposes its container.
struct DevelopDemoProductScenario {
    static let primaryProductID = ProductID(
        rawValue: UUID(uuid: (9, 4, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, 1))
    )

    /// The unpublished container must be discarded if any seed write fails.
    @MainActor
    static func seed(in container: ModelContainer, practice: Bool = false) throws {
        let context = ModelContext(container)
        let source = ProductLocalDataSource()
        let products = practice
            ? [("Champú Brisa 250 ml", 2)]
            : [("Champú DEMO hidratante", 8), ("Mascarilla DEMO nutritiva", 2)]
        for (index, productSeed) in products.enumerated() {
            let (name, units) = productSeed
            let suffix = UInt8(index + 1)
            let productID = index == 0 ? primaryProductID : ProductID(
                rawValue: UUID(uuid: (9, 4, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, suffix))
            )
            let product = try source.createProduct(
                id: productID,
                profile: ProductProfile(name: name),
                operationID: UUID(uuid: (9, 4, 0, 0, 0, 0, 64, 0, 144, 0, 0, 0, 0, 0, 0, suffix)),
                in: context
            )
            let movementID = StockMovementID(
                rawValue: UUID(uuid: (9, 6, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, suffix))
            )
            let movement = try PrepareStockAdjustmentUseCase()(
                id: movementID,
                productID: product.id,
                quantityDelta: units,
                reason: "Existencias iniciales DEMO",
                occurredAt: Date(timeIntervalSince1970: 1_790_640_000)
            )
            _ = try StockLocalDataSource().append(movement, in: context)
        }
    }
}
#endif
