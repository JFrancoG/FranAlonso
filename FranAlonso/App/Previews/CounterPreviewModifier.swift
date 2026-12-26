import SwiftData
import SwiftUI

/// Rehearses the counter with an empty client store and the same restricted factories as normal entry.
struct CounterPreviewModifier: PreviewModifier {
    static func makeSharedContext() throws -> AppPreviewModifier.Context {
        let container = try ModelContainer.inMemory(for: .franAlonso)
        try ProductPreviewFixtures.standard.seed(in: container.mainContext)
        try ServicePreviewFixtures.standard.seed(in: container.mainContext)
        let id = StockMovementID(rawValue: UUID(uuid: (20, 3, 0, 0, 0, 0, 64, 0, 128, 0, 0, 0, 0, 0, 0, 1)))
        let receipt = try StockMovement(
            id: id,
            productID: ProductPreviewFixtures.standard.primaryProduct.id,
            quantityDelta: 5,
            reason: "Recuento",
            occurredAt: Date(timeIntervalSinceReferenceDate: 12_000),
            origin: .manual(reference: id)
        )
        _ = try StockLocalDataSource().append(receipt, in: container.mainContext)
        let dependencies = AppDependencies.preview(modelContainer: container, profile: .counter)
        return AppPreviewModifier.Context(modelContainer: container, dependencies: dependencies)
    }

    func body(content: Content, context: AppPreviewModifier.Context) -> some View {
        content
            .modelContainer(context.modelContainer)
            .environment(\.appDependencies, context.dependencies)
    }
}
