import SwiftData

/// Adds independent catalogue groups without changing any of the published version-five models.
struct CatalogueCategoriesSchema: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(6, 0, 0) }
    static var models: [any PersistentModel.Type] {
        BillingDocumentsSchema.models + [CatalogueCategoryModel.self]
    }
}
