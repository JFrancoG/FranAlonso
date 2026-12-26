#if FRANALONSO_AUTH_FIXTURE
import Foundation

/// A current iCloud file is only the latest version known to this device.
/// This check does not establish which checkpoint the owner intended to restore.
struct CounterDownloadSignals {
    typealias Inspect = @Sendable (URL) throws -> CounterDownloadSignals

    var ubiquitous: Bool?
    var status: URLUbiquitousItemDownloadingStatus?
    var conflict: Bool?
    var downloading: Bool?
    var failed = false

    var canRead: Bool {
        guard !failed, conflict != true, downloading != true else { return false }
        guard ubiquitous == true else { return status == nil }
        return status == .current && conflict == false
    }

    /// Only a confirmed transfer without an error or conflict qualifies for automatic rechecking.
    func requireReadable() throws {
        if conflict == true {
            throw CounterBackupFailure.conflict
        }
        if ubiquitous == true, downloading == true, conflict == false, !failed {
            throw CounterBackupFailure.downloading
        }
        guard canRead else { throw CounterBackupFailure.download }
    }

    /// Fetch fresh provider evidence inside the coordinated read, for both the copy and the key.
    static func read(_ source: URL) throws -> CounterDownloadSignals {
        var url = source
        url.removeAllCachedResourceValues()
        let values = try url.resourceValues(forKeys: [
            .isUbiquitousItemKey,
            .ubiquitousItemDownloadingStatusKey,
            .ubiquitousItemHasUnresolvedConflictsKey,
            .ubiquitousItemIsDownloadingKey,
            .ubiquitousItemDownloadingErrorKey
        ])
        return CounterDownloadSignals(
            ubiquitous: values.isUbiquitousItem,
            status: values.ubiquitousItemDownloadingStatus,
            conflict: values.ubiquitousItemHasUnresolvedConflicts,
            downloading: values.ubiquitousItemIsDownloading,
            failed: values.ubiquitousItemDownloadingError != nil
        )
    }
}
#endif
