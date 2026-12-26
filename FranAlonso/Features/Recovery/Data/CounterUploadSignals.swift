#if FRANALONSO_AUTH_FIXTURE
import Foundation

/// A provider may expose no cloud metadata at all. Never infer upload from the selected path.
struct CounterUploadSignals {
    var ubiquitous: Bool?
    var uploaded: Bool?
    var uploading: Bool?
    var conflict: Bool?
    var failed = false

    var state: CounterBackupUpload {
        guard ubiquitous == true else { return .unknown }
        if failed || conflict == true {
            return .problem
        }
        if uploading == true || uploaded == false {
            return .pending
        }
        guard uploaded == true, uploading == false, conflict == false else { return .unknown }
        return .reported
    }

    /// Called only inside the coordinated read of each file. A missing signal cannot invalidate a readable file.
    static func read(_ source: URL) -> CounterBackupUpload {
        var url = source
        url.removeAllCachedResourceValues()
        let keys: Set<URLResourceKey> = [
            .isUbiquitousItemKey,
            .ubiquitousItemIsUploadedKey,
            .ubiquitousItemIsUploadingKey,
            .ubiquitousItemHasUnresolvedConflictsKey,
            .ubiquitousItemUploadingErrorKey
        ]
        guard let values = try? url.resourceValues(forKeys: keys) else { return .unknown }
        return CounterUploadSignals(
            ubiquitous: values.isUbiquitousItem,
            uploaded: values.ubiquitousItemIsUploaded,
            uploading: values.ubiquitousItemIsUploading,
            conflict: values.ubiquitousItemHasUnresolvedConflicts,
            failed: values.ubiquitousItemUploadingError != nil
        ).state
    }
}
#endif
