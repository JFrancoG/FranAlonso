#if FRANALONSO_AUTH_FIXTURE
import CryptoKit
import Foundation

/// Coordinates one user selection at a time. Never persists provider URLs, bookmarks or errors.
struct CounterTransferFiles {
    let id: UUID
    var name: String { String(id.uuidString.prefix(8)) }
    private static let copySuffix = "-Fran-DEMO.bin"
    private static let prefix = Data("FranAlonso.demo.v1\n".utf8)
    private static let archiveLimit = CounterStoreImage.maximumBytes + 28
    private static let keyLimit = 1024

    /// Compare directory identity as well as path. Renaming a folder does not separate the key.
    struct Location: Equatable {
        fileprivate let path: String
        fileprivate let identity: DirectoryID
        fileprivate let parents: Set<DirectoryID>

        func overlaps(_ other: Location) -> Bool {
            if identity == other.identity || parents.contains(other.identity) || other.parents.contains(identity) {
                return true
            }
            let left = path.lowercased().split(separator: "/")
            let right = other.path.lowercased().split(separator: "/")
            return left.starts(with: right) || right.starts(with: left)
        }
    }

    /// Repeated writes must stay in the two original directories, even if a path has been recycled.
    struct Folders: Equatable {
        let copies: Location
        let keys: Location
    }

    @concurrent
    static func folders(_ copies: URL, _ keys: URL) async throws -> Folders {
        let a = try access(copies) { try directory(copies) }
        let b = try access(keys) { try directory(keys) }
        guard !a.overlaps(b) else { throw CounterBackupFailure.sameFolder }
        return Folders(copies: a, keys: b)
    }

    struct Proof: Codable, Equatable {
        let version: Int
        let checkpoint: UUID
        let digest: Data

        var reference: String { String(checkpoint.uuidString.prefix(8)) }

        @concurrent
        func matches(_ archive: Data) async throws -> Bool {
            try Task.checkCancellation()
            return Data(SHA256.hash(data: archive)) == digest
        }
    }

    struct SelectedProof {
        let url: URL
        let proof: Proof
        let fingerprint: SHA256.Digest
        var folder: (url: URL, location: Location)?
    }

    @concurrent
    static func selectProof(_ url: URL, inspectDownload: CounterDownloadSignals.Inspect) async throws -> SelectedProof {
        try readProof(url, inspectDownload: inspectDownload)
    }

    @concurrent
    static func locateProof(
        in folder: URL,
        key: SelectedKey,
        inspectDownload: CounterDownloadSignals.Inspect
    ) async throws -> SelectedProof {
        try access(folder) {
            let location = try directory(folder)
            guard let keys = key.folder, !location.overlaps(keys.location) else {
                throw CounterBackupFailure.sameFolder
            }
            let url = proofURL(in: folder, checkpoint: key.checkpoint, id: key.checkpoint)
            var record = try readProof(url, inspectDownload: inspectDownload)
            guard record.proof.checkpoint == key.checkpoint else { throw CounterBackupFailure.proofMismatch }
            record.folder = (folder, location)
            return record
        }
    }

    @concurrent
    static func recheckProof(
        _ record: SelectedProof,
        inspectDownload: CounterDownloadSignals.Inspect
    ) async throws {
        func verify() throws {
            let current = try readProof(record.url, inspectDownload: inspectDownload)
            guard current.fingerprint == record.fingerprint else { throw CounterBackupFailure.invalid }
        }
        guard let folder = record.folder else { return try verify() }
        try access(folder.url) {
            guard try directory(folder.url) == folder.location else { throw CounterBackupFailure.invalid }
            try verify()
        }
    }

    private static func proofURL(in folder: URL, checkpoint: UUID, id: UUID) -> URL {
        folder.appending(component: "\(checkpoint.uuidString.prefix(8))-Check-DEMO-\(id.uuidString).bin")
    }

    private static func readProof(_ url: URL, inspectDownload: CounterDownloadSignals.Inspect) throws -> SelectedProof {
        let bytes = try read(url, limit: 1024, inspectDownload: inspectDownload).data
        let proof = try JSONDecoder().decode(Proof.self, from: bytes)
        guard proof.version == 1, proof.digest.count == SHA256.Digest.byteCount else {
            throw CounterBackupFailure.invalid
        }
        return SelectedProof(url: url, proof: proof, fingerprint: SHA256.hash(data: bytes))
    }

    /// Only a new folder grant may reset the directory identity or repair a missing confirmed record.
    struct RecordDestination {
        let location: Location
        var confirmed: UUID?
    }

    @concurrent
    static func recordDestination(_ folder: URL) async throws -> RecordDestination {
        try access(folder) {
            RecordDestination(location: try directory(folder))
        }
    }

    @concurrent
    static func writeProof(
        _ proof: Proof,
        to folder: URL,
        copies: URL,
        keys: URL,
        expected: Folders,
        excluding retired: [Location] = [],
        automatic: RecordDestination? = nil,
        inspectDownload: CounterDownloadSignals.Inspect,
        inspectUpload: @Sendable (URL) -> CounterBackupUpload = { _ in .unknown }
    ) async throws -> CounterBackupUpload {
        try access(folder) {
            let location = try directory(folder)
            if let automatic, automatic.location != location {
                throw CounterBackupFailure.invalid
            }
            guard !location.overlaps(expected.copies), !location.overlaps(expected.keys),
                  !retired.contains(where: location.overlaps) else {
                throw CounterBackupFailure.sameFolder
            }
            try access(copies) {
                guard try directory(copies) == expected.copies else { throw CounterBackupFailure.invalid }
            }
            try access(keys) {
                guard try directory(keys) == expected.keys else { throw CounterBackupFailure.invalid }
            }
            let id = automatic == nil ? UUID() : proof.checkpoint
            let url = proofURL(in: folder, checkpoint: proof.checkpoint, id: id)
            let encoder = JSONEncoder()
            encoder.outputFormatting = .sortedKeys
            let bytes = try encoder.encode(proof)
            if automatic?.confirmed != proof.checkpoint {
                do {
                    try write(bytes, at: url)
                } catch {
                    // A previous attempt may have completed the write just before cancellation.
                    try Task.checkCancellation()
                    guard automatic != nil else { throw error }
                }
            }
            let (stored, upload) = try read(
                url,
                limit: 1024,
                inspectDownload: inspectDownload,
                inspectUpload: inspectUpload
            )
            guard stored == bytes else { throw CounterBackupFailure.invalid }
            return upload
        }
    }

    /// A filename hint for the picker only. Never display arbitrary provider filenames or trust this for matching.
    static func reference(for url: URL) -> String? {
        let filename = url.lastPathComponent
        let code = String(filename.prefix(8))
        guard code.utf8.count == 8, filename == code + copySuffix,
              code.utf8.allSatisfy({ (48...57).contains($0) || (65...70).contains($0) }) else { return nil }
        return code
    }

    @concurrent
    func writeCopy(_ archive: Data, to folder: URL, expected: Location? = nil) async throws -> Location {
        guard archive.count <= Self.archiveLimit else { throw CounterBackupFailure.invalid }
        return try Self.access(folder) {
            let location = try Self.directory(folder)
            guard expected == nil || location == expected else { throw CounterBackupFailure.invalid }
            try Self.write(Self.prefix + archive, at: folder.appending(component: name + Self.copySuffix))
            return location
        }
    }

    @concurrent
    func writeKey(
        _ protection: ProtectedCounterBackup,
        to folder: URL,
        copyFolder: URL,
        separateFrom copy: Location,
        expected: Location? = nil
    ) async throws {
        try Self.access(folder) {
            let selected = try Self.directory(folder)
            guard !selected.overlaps(copy) else { throw CounterBackupFailure.sameFolder }
            guard expected == nil || selected == expected else { throw CounterBackupFailure.invalid }
            // The first folder may have moved while the second picker was open.
            try Self.access(copyFolder) {
                guard try Self.directory(copyFolder) == copy else { throw CounterBackupFailure.invalid }
            }
            let credential = try CounterTransferKey.encode(protection)
            try Self.write(credential, at: folder.appending(component: "\(name)-Key-DEMO.bin"))
        }
    }

    @concurrent
    static func selectCopy(_ url: URL, inspectDownload: CounterDownloadSignals.Inspect) async throws -> SHA256.Digest {
        let archive = try decodeArchive(url, inspectDownload: inspectDownload).data
        return SHA256.hash(data: archive)
    }

    @concurrent
    static func readCopy(
        _ url: URL,
        inspectDownload: CounterDownloadSignals.Inspect = CounterDownloadSignals.read,
        matching expected: SHA256.Digest? = nil
    ) async throws -> Data {
        let archive = try decodeArchive(url, inspectDownload: inspectDownload).data
        if let expected, SHA256.hash(data: archive) != expected {
            throw CounterBackupFailure.invalid
        }
        return archive
    }

    /// Address a single archive from the selected credential without enumerating any directory.
    @concurrent
    static func locateCopy(
        in folder: URL,
        checkpoint: UUID,
        excluding otherFolders: [Location] = [],
        inspectDownload: CounterDownloadSignals.Inspect
    ) async throws -> (archive: Data, location: Location) {
        try access(folder) {
            let location = try directory(folder)
            guard !otherFolders.contains(where: location.overlaps) else { throw CounterBackupFailure.sameFolder }
            let filename = String(checkpoint.uuidString.prefix(8)) + copySuffix
            let url = folder.appending(component: filename)
            return (try decodeArchive(url, inspectDownload: inspectDownload).data, location)
        }
    }

    /// Reacquire the original folder grants for the read-back, never a persisted bookmark.
    @concurrent
    func readBack(
        copies: URL,
        keys: URL,
        principal: String,
        expected: Folders,
        expectedKey: SHA256.Digest? = nil,
        inspectDownload: CounterDownloadSignals.Inspect,
        inspectUpload: @Sendable (URL) -> CounterBackupUpload
    ) async throws -> (Data, ProtectedCounterBackup, CounterBackupUpload, CounterBackupUpload) {
        func checkedKey(
            inspect: @Sendable (URL) -> CounterBackupUpload = { _ in .unknown }
        ) throws -> (protection: ProtectedCounterBackup, digest: SHA256.Digest, upload: CounterBackupUpload) {
            try Self.access(keys) {
                guard try Self.directory(keys) == expected.keys else { throw CounterBackupFailure.invalid }
                let url = keys.appending(component: "\(name)-Key-DEMO.bin")
                let key = try Self.credential(
                    url,
                    principal: principal,
                    inspectDownload: inspectDownload,
                    inspectUpload: inspect
                )
                guard key.protection.checkpoint == id else { throw CounterBackupFailure.invalid }
                return key
            }
        }
        let original = try checkedKey().digest
        if let expectedKey, expectedKey != original {
            throw CounterBackupFailure.keyChanged
        }
        let archive = try Self.access(copies) {
            guard try Self.directory(copies) == expected.copies else { throw CounterBackupFailure.invalid }
            let url = copies.appending(component: name + Self.copySuffix)
            return try Self.decodeArchive(url, inspectDownload: inspectDownload, inspectUpload: inspectUpload)
        }
        do {
            let current = try checkedKey(inspect: inspectUpload)
            guard current.digest == original else { throw CounterBackupFailure.keyChanged }
            return (archive.data, current.protection, archive.upload, current.upload)
        } catch is CancellationError {
            throw CancellationError()
        } catch CounterBackupFailure.invalid {
            throw CounterBackupFailure.keyChanged
        } catch let failure as CounterBackupFailure {
            throw failure
        } catch {
            try Task.checkCancellation()
            throw CounterBackupFailure.keyChanged
        }
    }

    private static func decodeArchive(
        _ url: URL,
        inspectDownload: CounterDownloadSignals.Inspect,
        inspectUpload: @Sendable (URL) -> CounterBackupUpload = { _ in .unknown }
    ) throws -> (data: Data, upload: CounterBackupUpload) {
        let (data, upload) = try read(
            url,
            limit: archiveLimit + prefix.count,
            inspectDownload: inspectDownload,
            inspectUpload: inspectUpload
        )
        guard data.starts(with: prefix), data.count > prefix.count + 28 else { throw CounterBackupFailure.invalid }
        return (Data(data.dropFirst(prefix.count)), upload)
    }

    private static func credential(
        _ url: URL,
        principal: String,
        inspectDownload: CounterDownloadSignals.Inspect,
        inspectUpload: @Sendable (URL) -> CounterBackupUpload = { _ in .unknown }
    ) throws -> (protection: ProtectedCounterBackup, digest: SHA256.Digest, upload: CounterBackupUpload) {
        let (data, upload) = try read(
            url,
            limit: keyLimit,
            inspectDownload: inspectDownload,
            inspectUpload: inspectUpload
        )
        return (try CounterTransferKey.protection(from: data, principal: principal), SHA256.hash(data: data), upload)
    }

    /// Keep the grant and its identity between steps. Reopen the key only after receiving the archive.
    struct SelectedKey {
        let checkpoint: UUID
        let digest: SHA256.Digest
        let file: URL
        let folder: (url: URL, location: Location)?
    }

    @concurrent
    static func selectKey(
        _ source: CounterFileSelection,
        expected: UUID?,
        reference: CounterBackupReference? = nil,
        principal: String,
        inspectDownload: CounterDownloadSignals.Inspect
    ) async throws -> SelectedKey {
        func select(
            _ url: URL,
            folder: (url: URL, location: Location)?
        ) throws -> SelectedKey {
            let key = try credential(url, principal: principal, inspectDownload: inspectDownload)
            return SelectedKey(
                checkpoint: key.protection.checkpoint,
                digest: key.digest,
                file: url,
                folder: folder
            )
        }
        switch source {
        case let .file(url):
            return try select(url, folder: nil)
        case let .folder(folder):
            guard let prefix = reference?.value ?? expected.map({ String($0.uuidString.prefix(8)) }) else {
                throw CounterBackupFailure.invalid
            }
            return try access(folder) {
                let location = try directory(folder)
                let file = folder.appending(component: prefix + "-Key-DEMO.bin")
                let key = try select(file, folder: (folder, location))
                guard key.checkpoint.uuidString.hasPrefix(prefix) else { throw CounterBackupFailure.proofMismatch }
                return key
            }
        }
    }

    @concurrent
    static func recheckKey(
        _ selected: SelectedKey,
        principal: String,
        inspectDownload: CounterDownloadSignals.Inspect
    ) async throws -> ProtectedCounterBackup {
        func reread() throws -> ProtectedCounterBackup {
            let key = try credential(selected.file, principal: principal, inspectDownload: inspectDownload)
            guard selected.digest == key.digest else { throw CounterBackupFailure.invalid }
            return key.protection
        }
        guard let folder = selected.folder else {
            return try reread()
        }
        return try access(folder.url) {
            guard try directory(folder.url) == folder.location else { throw CounterBackupFailure.invalid }
            return try reread()
        }
    }

    @concurrent
    static func readKey(
        _ url: URL,
        principal: String,
        inspectDownload: CounterDownloadSignals.Inspect
    ) async throws -> ProtectedCounterBackup {
        try credential(url, principal: principal, inspectDownload: inspectDownload).protection
    }

    private static func access<Value>(
        _ url: URL,
        operation: () throws -> Value
    ) throws -> Value {
        try Task.checkCancellation()
        guard url.isFileURL else { throw CounterBackupFailure.invalid }
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped {
                url.stopAccessingSecurityScopedResource()
            }
        }
        let values = try url.resourceValues(forKeys: [.isSymbolicLinkKey])
        guard values.isSymbolicLink != true else { throw CounterBackupFailure.invalid }
        return try operation()
    }

    private static func directory(_ url: URL) throws -> Location {
        guard try url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory == true else {
            throw CounterBackupFailure.invalid
        }
        let resolved = url.resolvingSymlinksInPath().standardizedFileURL
        let path = resolved.path(percentEncoded: false)
        let identity = try directoryID(at: path)
        // Keep only file identities. A provider may expose a grant without granting access to its parents.
        var parents: Set<DirectoryID> = []
        var parent = resolved.deletingLastPathComponent()
        while parent.pathComponents.count > 1 {
            try Task.checkCancellation()
            if let id = try? directoryID(at: parent.path(percentEncoded: false)) {
                parents.insert(id)
            }
            parent.deleteLastPathComponent()
        }
        return Location(path: path, identity: identity, parents: parents)
    }

    /// Retain the volume as well as the file number when detecting renamed ancestors across grants.
    fileprivate struct DirectoryID: Hashable {
        let volume: UInt64
        let file: UInt64
    }

    private static func directoryID(at path: String) throws -> DirectoryID {
        let attributes = try FileManager.default.attributesOfItem(atPath: path)
        guard let volume = attributes[.systemNumber] as? NSNumber,
              let file = attributes[.systemFileNumber] as? NSNumber else {
            throw CounterBackupFailure.invalid
        }
        return DirectoryID(volume: volume.uint64Value, file: file.uint64Value)
    }

    private static func write(_ data: Data, at url: URL) throws {
        var error: NSError?
        var outcome: Result<Void, any Error>?
        NSFileCoordinator().coordinate(writingItemAt: url, error: &error) { destination in
            outcome = Result {
                try Task.checkCancellation()
                try data.write(to: destination, options: [.withoutOverwriting, .completeFileProtection])
            }
        }
        guard error == nil, let outcome else { throw CounterBackupFailure.invalid }
        try outcome.get()
    }

    /// Check both declared and actual length. A provider can change the file during access.
    private static func read(
        _ url: URL,
        limit: Int,
        inspectDownload: CounterDownloadSignals.Inspect,
        inspectUpload: @Sendable (URL) -> CounterBackupUpload = { _ in .unknown }
    ) throws -> (data: Data, upload: CounterBackupUpload) {
        try access(url) {
            var error: NSError?
            var outcome: Result<(Data, CounterBackupUpload), any Error>?
            NSFileCoordinator().coordinate(readingItemAt: url, error: &error) { source in
                outcome = Result {
                    try Task.checkCancellation()
                    try inspectDownload(source).requireReadable()
                    let info = try source.resourceValues(forKeys: [.isRegularFileKey, .isSymbolicLinkKey, .fileSizeKey])
                    guard info.isRegularFile == true, info.isSymbolicLink != true,
                          let size = info.fileSize, (1...limit).contains(size) else {
                        throw CounterBackupFailure.invalid
                    }
                    let file = try FileHandle(forReadingFrom: source)
                    defer { try? file.close() }
                    var data = Data()
                    while let bytes = try file.read(upToCount: min(65_536, size + 1 - data.count)), !bytes.isEmpty {
                        try Task.checkCancellation()
                        data.append(bytes)
                        guard data.count <= size else { throw CounterBackupFailure.invalid }
                    }
                    guard data.count == size else { throw CounterBackupFailure.invalid }
                    try inspectDownload(source).requireReadable()
                    return (data, inspectUpload(source))
                }
            }
            guard error == nil, let outcome else { throw CounterBackupFailure.invalid }
            return try outcome.get()
        }
    }
}

extension CounterTransferFiles {
    /// New exports always get a fresh identity. Reopening uses the verified checkpoint instead.
    init() {
        self.init(id: UUID())
    }
}
#endif
