import Foundation
import SwiftData

extension ModelContainer {
    /// Creates the disk-backed application container for an explicit schema.
    static func production(
        for schema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil
    ) throws -> ModelContainer {
        try configured(
            for: schema,
            migrationPlan: migrationPlan,
            configurationName: "FranAlonso",
            isStoredInMemoryOnly: false
        )
    }

    /// Creates an isolated in-memory container for tests and previews.
    static func inMemory(
        for schema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)? = nil
    ) throws -> ModelContainer {
        try configured(
            for: schema,
            migrationPlan: migrationPlan,
            configurationName: "FranAlonsoInMemory",
            isStoredInMemoryOnly: true
        )
    }

    private static func configured(
        for schema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)?,
        configurationName: String,
        isStoredInMemoryOnly: Bool
    ) throws -> ModelContainer {
        let configuration = ModelConfiguration(
            configurationName,
            schema: schema,
            isStoredInMemoryOnly: isStoredInMemoryOnly,
            allowsSave: true,
            groupContainer: .none,
            cloudKitDatabase: .none
        )

        return try openChecked(for: schema, migrationPlan: migrationPlan, configuration: configuration)
    }

    /// Rejects evidence of an incomplete disk store before SwiftData can initialize a replacement.
    /// A completely missing file set remains indistinguishable from first launch.
    static func openChecked(
        for schema: Schema,
        migrationPlan: (any SchemaMigrationPlan.Type)?,
        configuration: ModelConfiguration
    ) throws -> ModelContainer {
        if !configuration.isStoredInMemoryOnly {
            try checkStoreFiles(at: configuration.url)
        }
        return try ModelContainer(for: schema, migrationPlan: migrationPlan, configurations: [configuration])
    }

    private static func checkStoreFiles(at url: URL) throws {
        let path = url.path(percentEncoded: false)
        if let file = try attributes(at: path) {
            guard file[.type] as? FileAttributeType == .typeRegular,
                  let size = file[.size] as? NSNumber, size.uint64Value > 0 else {
                throw StoreOpeningFailure.incomplete
            }
            return
        }
        for suffix in ["-wal", "-shm", "-journal"] {
            if try attributes(at: path + suffix) != nil {
                throw StoreOpeningFailure.incomplete
            }
        }
    }

    /// A protected or otherwise unreadable path must not be interpreted as absence.
    private static func attributes(at path: String) throws -> [FileAttributeKey: Any]? {
        do {
            return try FileManager.default.attributesOfItem(atPath: path)
        } catch {
            let failure = error as NSError
            guard failure.domain == NSCocoaErrorDomain,
                  [NSFileNoSuchFileError, NSFileReadNoSuchFileError].contains(failure.code) else {
                throw error
            }
            return nil
        }
    }
}

private enum StoreOpeningFailure: Error {
    case incomplete
}
