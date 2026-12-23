import SwiftData
import SwiftUI

/// Seeds the large inventory preview in its own local store without affecting shared form previews.
struct InventoryPreviewModifier: PreviewModifier {
    static func makeSharedContext() throws -> AppPreviewModifier.Context {
        let container = try ModelContainer.inMemory(for: Schema.franAlonso)
        for product in ProductPreviewFixtures.list250 {
            container.mainContext.insert(ProductModel(product))
        }
        try container.mainContext.save()
        return .init(modelContainer: container, dependencies: .preview(modelContainer: container))
    }

    func body(content: Content, context: AppPreviewModifier.Context) -> some View {
        content
            .modelContainer(context.modelContainer)
            .environment(\.appDependencies, context.dependencies)
    }
}
