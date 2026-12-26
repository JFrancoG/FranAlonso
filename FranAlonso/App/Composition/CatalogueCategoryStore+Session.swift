extension CatalogueCategoryStore {
    /// Shares a fresh local index across the authenticated shell without retaining a model context.
    static func localForSession() -> CatalogueCategoryStore {
        let source = CatalogueCategoryDataSource()
        return CatalogueCategoryStore(read: source.read, write: source.save, remove: source.remove)
    }
}
