#if FRANALONSO_AUTH_FIXTURE
import Foundation
import SwiftData
import Testing

@testable import FranAlonso

@MainActor
@Suite("Automatic counter copies for one foreground window")
struct CounterAutomaticBackupTests {
    @Test
    func copiesOnlyChangesAndReviewsInAnotherSessionWithoutReplacingItsInventory() async throws {
        try await withFolders { source, model, copies, keys in
            let auto = try #require(model.automatic)
            #expect(auto.phase == .off)
            await auto.check()
            #expect(try files(copies).isEmpty)
            configure(auto, copies, keys)
            await auto.check()
            let first = try #require(auto.receipt)
            await auto.check()
            #expect(auto.receipt == first)
            #expect(try files(copies).count == 1)
            #expect(try files(keys).count == 1)
            try addUnit(in: source)
            await auto.check()
            let last = try #require(auto.receipt)
            #expect(last.reference != first.reference)
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            #expect(model.summary == nil)
            auto.stop()
            #expect(auto.receipt == nil)
            await source.signOut()

            let target = try await DemoTestSession.make(configuration: .counter)
            defer { target.observation.cancel() }
            let receiving = try #require(target.composition.dependencies.makeCounterBackup?())
            receiving.startImport()
            let transfer = try #require(receiving.transfer)
            for folder in [copies, keys] {
                let url = try #require(files(folder).first { $0.lastPathComponent.hasPrefix(last.reference) })
                transfer.choose()
                transfer.selected(.success([url]))
                await transfer.perform()
            }
            #expect(transfer.review?.date == last.date)
            #expect(transfer.review?.reference == last.reference)
            #expect(transfer.review?.report.stock.map(\.units).sorted() == [2, 9])
            let context = ModelContext(target.composition.modelContainer)
            let id = DevelopDemoProductScenario.primaryProductID
            #expect(try StockLocalDataSource().quantity(for: id, in: context) == 8)
        }
    }

    @Test
    func rejectsOverlappingFoldersBeforeWritingAndStopsAfterSignOut() async throws {
        try await withFolders { session, model, copies, keys in
            let auto = try #require(model.automatic)
            let nested = copies.appending(component: "inside")
            try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: false)
            for (one, two) in [(copies, copies), (copies, nested), (nested, copies)] {
                configure(auto, one, two)
                await auto.check()
                #expect(auto.phase == .sameFolder)
                #expect(try files(copies).map(\.lastPathComponent) == ["inside"])
                #expect(try files(nested).isEmpty)
                auto.stop()
            }
            configure(auto, copies, keys)
            await session.signOut()
            try await session.signIn()
            await auto.check()
            #expect(auto.phase == .denied)
            #expect(try files(keys).isEmpty)
        }
    }

    @Test
    func replacingBothFilesWithAnEquivalentExportDoesNotPassVerification() async throws {
        try await withFolders { session, model, copies, keys in
            let auto = try #require(model.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let expected = try #require(auto.receipt)
            let other = try #require(session.composition.dependencies.makeCounterBackup?()?.automatic)
            configure(other, copies, keys)
            await other.check()
            let foreign = try #require(other.receipt)
            for folder in [copies, keys] {
                let paths = try files(folder)
                let old = try #require(paths.first { $0.lastPathComponent.hasPrefix(expected.reference) })
                let new = try #require(paths.first { $0.lastPathComponent.hasPrefix(foreign.reference) })
                try FileManager.default.removeItem(at: old)
                try FileManager.default.moveItem(at: new, to: old)
            }
            await auto.check()
            #expect(auto.phase == .failed)
            #expect(auto.receipt == expected)
            #expect(auto.requestID == nil)
        }
    }

    @Test
    func missingKeyPausesUntilRetryAndReplacedFolderCannotReceiveMoreCopies() async throws {
        try await withFolders { session, model, copies, keys in
            let auto = try #require(model.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let first = try #require(auto.receipt)
            let key = try #require(files(keys).first)
            let held = keys.appending(component: "held")
            try FileManager.default.moveItem(at: key, to: held)
            try addUnit(in: session)
            await auto.check()
            #expect(auto.phase == .failed)
            #expect(auto.receipt == first)
            try FileManager.default.moveItem(at: held, to: key)
            await auto.check()
            #expect(try files(copies).count == 1)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .active)
            #expect(try files(copies).count == 2)
            let moved = keys.deletingLastPathComponent().appending(component: "oldKeys")
            try FileManager.default.moveItem(at: keys, to: moved)
            try FileManager.default.createDirectory(at: keys, withIntermediateDirectories: false)
            for url in try files(moved) {
                try FileManager.default.copyItem(at: url, to: keys.appending(component: url.lastPathComponent))
            }
            await auto.check()
            #expect(auto.phase == .failed)
        }
    }

    @Test
    func pausedNoticeReopensTheAffectedWindowWithoutReplacingItsBackup() async throws {
        try await withFolders { _, model, copies, keys in
            let shell = AppShellViewModel(profile: .counter)
            shell.presentBackup { model }
            shell.showsBackup = false
            shell.selectedSection = .history
            let auto = try #require(model.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let verified = try #require(auto.receipt)
            let key = try #require(files(keys).first)
            try FileManager.default.removeItem(at: key)
            await auto.check()
            #expect(auto.needsAttention)
            shell.reviewAutomaticBackups { nil }
            #expect(shell.selectedSection == .inventory)
            #expect(shell.showsBackup)
            #expect(shell.backup === model)
            #expect(auto.receipt == verified)
            auto.stop()
            shell.showsBackup = false
            shell.selectedSection = .history
            shell.reviewAutomaticBackups { nil }
            #expect(shell.selectedSection == .history)
            #expect(!shell.showsBackup)
        }
    }

    @Test
    func pauseAnnouncementWaitsForManualWorkAndIsNotRepeated() async throws {
        try await withFolders { _, model, copies, keys in
            let shell = AppShellViewModel(profile: .counter)
            shell.presentBackup { model }
            let auto = try #require(model.automatic)
            model.requestCreation()
            await model.perform()
            configure(auto, copies, keys)
            await auto.check()
            let key = try #require(files(keys).first)
            try FileManager.default.removeItem(at: key)

            model.startImport()
            model.transfer?.choose()
            await auto.check()
            #expect(shell.backupPause?.location == .blocked)
            #expect(!shell.takePauseAnnouncement())
            model.transfer?.cancelPicker()
            #expect(!shell.takePauseAnnouncement())
            model.endTransfer()
            #expect(shell.backupPause?.location == .panel)
            #expect(shell.takePauseAnnouncement())
            model.requestCreation()
            #expect(shell.backupPause?.location == .blocked)
            #expect(!shell.takePauseAnnouncement())
            model.cancelReplacement()
            #expect(!shell.takePauseAnnouncement())

            auto.retry()
            #expect(!shell.takePauseAnnouncement())
            model.requestCreation()
            await auto.check()
            #expect(!shell.takePauseAnnouncement())
            model.confirmReplacement()
            #expect(shell.backupPause?.location == .blocked)
            #expect(!shell.takePauseAnnouncement())
            await model.perform()
            #expect(shell.takePauseAnnouncement())
            #expect(!shell.takePauseAnnouncement())

            auto.retry()
            #expect(!shell.takePauseAnnouncement())
            model.startExport()
            await auto.check()
            #expect(!shell.takePauseAnnouncement())
            shell.showsBackup = false
            #expect(shell.backupPause?.location == .outside)
            #expect(shell.takePauseAnnouncement())
            model.cancelWork()
            #expect(!shell.takePauseAnnouncement())

            shell.reviewAutomaticBackups { nil }
            #expect(!shell.takePauseAnnouncement())
            auto.retry()
            await auto.check()
            #expect(shell.takePauseAnnouncement())
            #expect(!shell.takePauseAnnouncement())
            auto.retry()
            #expect(!shell.takePauseAnnouncement())
            await auto.check()
            #expect(shell.backupPause?.location == .panel)
            #expect(!shell.takePauseAnnouncement())
            auto.stop()
            #expect(shell.backupPause == nil)
            #expect(!shell.takePauseAnnouncement())
        }
    }

    @Test
    func monitorUsesOneCheckPerTickAndIgnoresCancellationAndLateResults() async throws {
        var count = 0
        let now = Date()
        let auto = CounterAutomaticBackupViewModel { _, _ in
            CounterBackupCheck {
                count += 1
                return CounterBackupReceipt(date: now, reference: "AB12AB12")
            }
        }
        let folder = FileManager.default.temporaryDirectory
        configure(auto, folder, folder)
        let id = try #require(auto.requestID)
        await auto.monitor(id) {
            if count == 2 {
                throw CancellationError()
            }
        }
        #expect(count == 2)
        await auto.monitor(id) {
            auto.stop()
        }
        #expect(count == 3)
        await auto.monitor(id) {
            Issue.record("A stopped monitor must not schedule another check")
        }
        #expect(count == 3)
        #expect(auto.receipt == nil)

        weak var owner: CounterAutomaticBackupViewModel?
        let late = CounterAutomaticBackupViewModel { _, _ in
            CounterBackupCheck {
                owner?.stop()
                return CounterBackupReceipt(date: now, reference: "AB12AB12")
            }
        }
        owner = late
        configure(late, folder, folder)
        await late.check()
        #expect(late.phase == .off)
        #expect(late.receipt == nil)
        late.start()
        late.choose()
        late.cancelSetup()
        late.selected(.success([folder]))
        #expect(late.phase == .off)
    }

    @Test
    func interruptedCheckCannotContinueWritingAfterStop() async throws {
        try await withFolders { session, _, copies, keys in
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            weak var owner: CounterAutomaticBackupViewModel?
            var reads = 0
            let service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: {
                    reads += 1
                    if reads == 2 {
                        owner?.stop()
                    }
                    return snapshot
                },
                makeDestination: { throw CounterBackupFailure.invalid }
            )
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            owner = auto
            configure(auto, copies, keys)
            await auto.check()
            #expect(reads == 2)
            #expect(auto.phase == .off)
            #expect(try files(copies).isEmpty)
            #expect(try files(keys).isEmpty)
        }
    }

    @Test
    func providerEvidenceMustBeExplicitAndConsistent() {
        var signals = CounterUploadSignals()
        #expect(signals.state == .unknown)
        signals.uploaded = true
        #expect(signals.state == .unknown)
        signals.ubiquitous = true
        #expect(signals.state == .unknown)
        signals.conflict = false
        signals.uploading = false
        #expect(signals.state == .reported)
        signals.uploading = true
        #expect(signals.state == .pending)
        signals.uploaded = false
        signals.uploading = false
        #expect(signals.state == .pending)
        signals.uploaded = true
        signals.conflict = true
        #expect(signals.state == .problem)
        signals.conflict = false
        signals.failed = true
        #expect(signals.state == .problem)
    }

    @Test
    func unchangedCopyRefreshesItsUploadStatusWithoutWritingAnotherPair() async throws {
        try await withFolders { session, _, copies, keys in
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: { snapshot },
                makeDestination: { try .inMemory(for: .franAlonso) }
            )
            let marker = copies.deletingLastPathComponent().appending(component: "uploaded")
            let schedule = CounterBackupSchedule(
                service: service,
                copies: copies,
                keys: keys,
                inspectUpload: { url in
                    guard url.lastPathComponent.hasSuffix("-Fran-DEMO.bin") else { return .problem }
                    return FileManager.default.fileExists(atPath: marker.path()) ? .reported : .pending
                }
            )
            let first = try await schedule.check()
            #expect(first.upload == .pending)
            try Data([1]).write(to: marker)
            let next = try await schedule.check()
            #expect(next.reference == first.reference)
            #expect(next.date == first.date)
            #expect(next.upload == .reported)
            #expect(try files(copies).count == 1)
            #expect(try files(keys).count == 1)
        }
    }

    @Test
    func trustedKeyLocatesOnlyItsCopyAndRejectsRenamedSubstitutesAndLinks() async throws {
        try await withFolders { session, model, copies, keys in
            let auto = try #require(model.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let old = try #require(files(copies).first)
            try addUnit(in: session)
            await auto.check()
            let receipt = try #require(auto.receipt)
            auto.stop()
            let key = try #require(files(keys).first { $0.lastPathComponent.hasPrefix(receipt.reference) })
            let renamed = keys.appending(component: "trusted.bin")
            try FileManager.default.moveItem(at: key, to: renamed)
            let correct = try #require(files(copies).first { $0.lastPathComponent.hasPrefix(receipt.reference) })
            let saved = try Data(contentsOf: correct)
            try Data(contentsOf: old).write(to: correct)
            let target = try await DemoTestSession.make(configuration: .counter)
            defer { target.observation.cancel() }
            let panel = try #require(target.composition.dependencies.makeCounterBackup?())
            panel.startLookup()
            let transfer = try #require(panel.transfer)
            #expect(transfer.step == .trustedKey)
            await select(renamed, in: transfer)
            #expect(transfer.reference == receipt.reference)
            #expect(transfer.step == .copyFolder)
            #expect(transfer.selectsFolder)
            transfer.choose()
            transfer.cancelPicker()
            #expect(transfer.step == .copyFolder)
            for folder in [keys, copies] {
                await select(folder, in: transfer)
                #expect(transfer.failure == .unavailable)
                #expect(transfer.review == nil)
            }
            try FileManager.default.removeItem(at: correct)
            let external = keys.appending(component: "other.bin")
            try saved.write(to: external)
            try FileManager.default.createSymbolicLink(at: correct, withDestinationURL: external)
            await select(copies, in: transfer)
            #expect(transfer.failure == .unavailable)
            #expect(transfer.review == nil)
            try FileManager.default.removeItem(at: correct)
            try saved.write(to: correct)
            await select(copies, in: transfer)
            #expect(transfer.review?.reference == receipt.reference)
            #expect(transfer.review?.date == receipt.date)
            #expect(transfer.review?.report.stock.map(\.units).sorted() == [2, 9])
            let context = ModelContext(target.composition.modelContainer)
            let id = DevelopDemoProductScenario.primaryProductID
            #expect(try StockLocalDataSource().quantity(for: id, in: context) == 8)
        }
    }

    @Test
    func closingOrChangingSessionRevokesFolderLookup() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let key = try #require(files(keys).first)
            auto.stop()
            for close in [true, false] {
                panel.startLookup()
                let transfer = try #require(panel.transfer)
                await select(key, in: transfer)
                #expect(transfer.step == .copyFolder)
                transfer.choose()
                if close {
                    panel.cancelWork()
                } else {
                    await session.signOut()
                    try await session.signIn()
                }
                transfer.selected(.success([copies]))
                await transfer.perform()
                #expect(transfer.step == .denied)
                #expect(transfer.review == nil)
            }
        }
    }

    @Test
    func onlyTheCurrentUploadIsAnnouncedOnceAfterManualWork() async throws {
        try await withFolders { session, _, copies, keys in
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: { snapshot },
                makeDestination: { try .inMemory(for: .franAlonso) }
            )
            var states = [CounterBackupUpload.pending, .problem, .pending, .problem, .reported, .problem].makeIterator()
            let auto = CounterAutomaticBackupViewModel { _, _ in
                CounterBackupCheck {
                    CounterBackupReceipt(date: Date(), reference: "AB12AB12", upload: states.next() ?? .problem)
                }
            }
            let panel = CounterBackupViewModel(
                create: service.capture,
                lookupCopy: service.lookupCopy,
                automatic: auto
            )
            configure(auto, copies, keys)
            await auto.check()
            #expect(panel.takeUploadAnnouncement()?.state == .pending)
            panel.requestCreation()
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            await panel.perform()
            #expect(panel.takeUploadAnnouncement()?.state == .problem)
            #expect(panel.takeUploadAnnouncement() == nil)

            panel.requestCreation()
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            panel.cancelReplacement()
            #expect(panel.takeUploadAnnouncement()?.state == .pending)
            panel.startLookup()
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            panel.endTransfer()
            #expect(panel.takeUploadAnnouncement()?.state == .reported)
            #expect(panel.takeUploadAnnouncement() == nil)

            panel.requestRestoration()
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            auto.stop()
            await panel.perform()
            #expect(panel.takeUploadAnnouncement() == nil)
            configure(auto, copies, keys)
            await auto.check()
            #expect(panel.takeUploadAnnouncement()?.state == .problem)
            auto.stop()
            configure(auto, copies, keys)
            await auto.check()
            #expect(panel.takeUploadAnnouncement()?.state == .problem)
            #expect(panel.takeUploadAnnouncement() == nil)
        }
    }

    @Test
    func immediateCheckReusesThePairUntilStockChanges() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            auto.checkNow()
            #expect(auto.requestID == nil)
            configure(auto, copies, keys)
            let initial = try #require(auto.requestID)
            let now = Date(timeIntervalSince1970: 1_790_641_200)
            await auto.check(now: { now })
            let first = try #require(auto.receipt)
            auto.checkNow()
            let next = try #require(auto.requestID)
            #expect(next != initial && auto.phase == .checking)
            auto.checkNow()
            #expect(auto.requestID == next)
            await auto.monitor(initial) {
                Issue.record("An earlier timer should no longer run")
            }
            await auto.check(now: { now.addingTimeInterval(5) })
            #expect(auto.checkedAt == now.addingTimeInterval(5))
            #expect(auto.receipt == first)
            #expect(try files(copies).count == 1)
            try addUnit(in: session)
            auto.checkNow()
            let changed = try #require(auto.requestID)
            await auto.monitor(changed) { throw CancellationError() }
            let second = try #require(auto.receipt)
            #expect(second.reference != first.reference)
            #expect(try files(keys).count == 2)
            let key = try #require(files(keys).first { $0.lastPathComponent.hasPrefix(second.reference) })
            panel.startLookup()
            let lookup = try #require(panel.transfer)
            await select(key, in: lookup)
            await select(copies, in: lookup)
            #expect(lookup.review?.reference == second.reference)
            #expect(lookup.review?.report.stock.contains { $0.units == 9 } == true)
            auto.stop()
            #expect(auto.checkedAt == nil)
        }
    }

    @Test
    func immediateRequestCannotInterruptAnActivePeriodicWrite() async throws {
        let folder = FileManager.default.temporaryDirectory
        weak var owner: CounterAutomaticBackupViewModel?
        let auto = CounterAutomaticBackupViewModel { _, _ in
            CounterBackupCheck {
                owner?.checkNow()
                return CounterBackupReceipt(date: .distantPast, reference: "AB12AB12")
            }
        }
        owner = auto
        configure(auto, folder, folder)
        let id = try #require(auto.requestID)
        await auto.check()
        await auto.check()
        #expect(auto.requestID == id)
        #expect(auto.phase == .active)
    }

    @Test
    func aChangeDuringReadBackDoesNotConfirmAnOutdatedPair() async throws {
        try await withFolders { session, _, copies, keys in
            let old = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            try addUnit(in: session)
            let new = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            var reads = 0
            let service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: {
                    reads += 1
                    return reads > 2 ? new : old
                },
                makeDestination: { try .inMemory(for: .franAlonso) }
            )
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            #expect(auto.phase == .failed)
            #expect(auto.receipt == nil && auto.checkedAt == nil)
            #expect(try files(copies).count == 1)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .active)
            #expect(try files(copies).count == 2)
            auto.stop()
        }
    }

    @Test
    func onlyCurrentUnambiguousCloudFilesCanBeReviewed() {
        var signals = CounterDownloadSignals()
        #expect(signals.canRead)
        signals.ubiquitous = true
        #expect(!signals.canRead)
        signals.conflict = false
        signals.status = .notDownloaded
        #expect(!signals.canRead)
        signals.status = .downloaded
        #expect(!signals.canRead)
        signals.status = .current
        #expect(signals.canRead)
        signals.downloading = true
        #expect(!signals.canRead)
        signals.downloading = false
        signals.conflict = true
        #expect(!signals.canRead)
        signals.conflict = false
        signals.failed = true
        #expect(!signals.canRead)
        signals.ubiquitous = false
        #expect(!signals.canRead)
    }

    @Test(arguments: [true, false])
    func unavailableCloudFileBlocksVerificationAndBothRestoreRoutes(keyBlocked: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let marker = copies.deletingLastPathComponent().appending(component: "stale")
            let identity = try #require(session.root.protectedAccessIdentity)
            var service = CounterBackupService(
                principal: "qa",
                authorized: { session.root.protectedAccessIdentity == identity },
                read: { snapshot },
                makeDestination: { try .inMemory(for: .franAlonso) }
            )
            service.inspectDownload = { url in
                let blocked = url.lastPathComponent.contains("-Key-") == keyBlocked
                    && FileManager.default.fileExists(atPath: marker.path())
                return CounterDownloadSignals(
                    ubiquitous: true,
                    status: blocked ? .downloaded : .current,
                    conflict: false
                )
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            let receipt = try #require(auto.receipt)
            let copy = try #require(files(copies).first)
            let key = try #require(files(keys).first)
            try Data([1]).write(to: marker)
            auto.checkNow()
            await auto.check()
            #expect(auto.phase == .failed && auto.pauseReason == .download)
            #expect(auto.receipt == receipt)
            let manual = CounterTransferViewModel(action: service.importCopy)
            let lookup = CounterTransferViewModel(action: service.lookupCopy)
            await select(copy, in: manual)
            await select(key, in: lookup)
            if keyBlocked {
                await select(key, in: manual)
            } else {
                await select(copies, in: lookup)
            }
            #expect(manual.failure == .download && manual.review == nil)
            #expect(lookup.failure == .download && lookup.review == nil)
            #expect(!manual.canRetryFolder)
            #expect(lookup.canRetryFolder == !keyBlocked)
            if !keyBlocked {
                lookup.retryInFolder()
                let id = try #require(lookup.requestID)
                lookup.retryInFolder()
                lookup.choose()
                #expect(lookup.requestID == id && !lookup.showsPicker)
                await lookup.perform()
                #expect(lookup.canRetryFolder && lookup.failure == .download)
            }
            try FileManager.default.removeItem(at: marker)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .active && auto.pauseReason != .download)
            #expect(auto.receipt == receipt)
            if keyBlocked {
                await select(key, in: lookup)
                await select(copies, in: lookup)
            } else {
                lookup.retryInFolder()
                await lookup.perform()
            }
            #expect(lookup.review?.reference == receipt.reference)
            #expect(!lookup.canRetryFolder)
            if !keyBlocked {
                let revoked = CounterTransferViewModel(action: service.lookupCopy)
                await select(key, in: revoked)
                try Data([1]).write(to: marker)
                await select(copies, in: revoked)
                #expect(revoked.canRetryFolder)
                await session.signOut()
                revoked.retryInFolder()
                await revoked.perform()
                #expect(revoked.step == .denied && !revoked.canRetryFolder && revoked.reference == nil)
            } else {
                await session.signOut()
            }
            await select(keyBlocked ? key : copy, in: manual)
            #expect(manual.step == .denied)
            auto.stop()
        }
    }

    @Test(arguments: [true, false])
    func retryVerifiesTheAlreadyWrittenPairWithoutWritingAgain(keyBlocked: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let marker = copies.deletingLastPathComponent().appending(component: "stale")
            try Data([1]).write(to: marker)
            var service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: { snapshot },
                makeDestination: { try .inMemory(for: .franAlonso) }
            )
            service.inspectDownload = { url in
                let blocked = url.lastPathComponent.contains("-Key-") == keyBlocked
                    && FileManager.default.fileExists(atPath: marker.path())
                return CounterDownloadSignals(
                    ubiquitous: true,
                    status: blocked ? .downloaded : .current,
                    conflict: false
                )
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            let copy = try #require(files(copies).first)
            let key = try #require(files(keys).first)
            #expect(auto.phase == .failed && auto.pauseReason == .download && auto.receipt == nil)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .failed && auto.pauseReason == .download && auto.receipt == nil)
            try FileManager.default.removeItem(at: marker)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .active)
            #expect(auto.receipt?.reference == String(copy.lastPathComponent.prefix(8)))
            #expect(try files(copies) == [copy])
            #expect(try files(keys) == [key])
            auto.stop()
        }
    }

    @Test
    func revertingStockDoesNotHideAReplacedPendingCopy() async throws {
        try await withFolders { session, _, copies, keys in
            let old = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            try addUnit(in: session)
            let new = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let marker = copies.deletingLastPathComponent().appending(component: "changed")
            var service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: { FileManager.default.fileExists(atPath: marker.path()) ? new : old },
                makeDestination: { try .inMemory(for: .franAlonso) }
            )
            service.inspectDownload = { url in
                let previous = try? String(contentsOf: marker, encoding: .utf8)
                let blocked = previous.map { !url.lastPathComponent.hasPrefix($0) } ?? false
                return CounterDownloadSignals(
                    ubiquitous: true,
                    status: blocked ? .downloaded : .current,
                    conflict: false
                )
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            let receipt = try #require(auto.receipt)
            let original = try #require(files(copies).first)
            try Data(receipt.reference.utf8).write(to: marker)
            await auto.check()
            #expect(auto.phase == .failed && auto.receipt == receipt && auto.pauseReason == .download)
            let pending = try #require(files(copies).first { $0 != original })
            try Data(contentsOf: original).write(to: pending)
            try FileManager.default.removeItem(at: marker)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .failed && auto.receipt == receipt && auto.pauseReason != .download)
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            auto.stop()
        }
    }

    @Test
    func folderRetryCannotOutliveTheSelectionOrTransfer() async throws {
        try await withFolders { _, _, copies, keys in
            let model = CounterTransferViewModel(
                action: .lookup(reference: "C7A426F8") { folder in
                    guard case let .folder(url) = folder, url == copies else { throw CounterBackupFailure.invalid }
                    throw CounterBackupFailure.download
                }
            )
            await select(copies, in: model)
            #expect(model.canRetryFolder)
            model.choose()
            #expect(!model.canRetryFolder)
            model.cancelPicker()
            #expect(model.canRetryFolder)
            await select(keys, in: model)
            model.retryInFolder()
            #expect(model.failure == .unavailable && !model.canRetryFolder && model.requestID == nil)
            await select(copies, in: model)
            model.retryInFolder()
            #expect(model.requestID != nil)
            model.invalidate()
            await model.perform()
            model.retryInFolder()
            #expect(model.step == .denied && model.requestID == nil && !model.canRetryFolder)
        }
    }

    @Test
    func repeatedPickerFailuresEachExposeANewErrorForFocus() {
        let model = CounterTransferViewModel(
            action: .lookup(reference: "C7A426F8") { _ in throw CounterBackupFailure.invalid }
        )
        for _ in 0..<2 {
            model.choose()
            #expect(model.showsPicker && model.failure == nil)
            model.selected(.failure(CounterBackupFailure.invalid))
            #expect(model.failure == .unavailable && !model.canRetryFolder)
        }
    }

    @Test
    func automaticReceiptRequiresAnIsolatedRebuildOnlyForEachNewPair() async throws {
        try await withFolders { session, _, copies, keys in
            let source = session.composition.modelContainer
            let original = try CounterBackupSnapshot.read(from: source, principal: "qa")
            var attempts = 0
            let service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: { try CounterBackupSnapshot.read(from: source, principal: "qa") },
                makeDestination: {
                    attempts += 1
                    if attempts == 1 {
                        return source
                    }
                    if attempts == 3 {
                        throw CounterBackupFailure.invalid
                    }
                    return try .inMemory(for: .franAlonso)
                }
            )
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            #expect(try CounterBackupSnapshot.read(from: source, principal: "qa") == original)
            try #require(auto.phase == .failed && auto.receipt == nil && auto.checkedAt == nil)
            #expect(auto.pauseReason == .reconstruction)
            let first = try #require(files(copies).first)
            auto.retry()
            #expect(auto.pauseReason == nil)
            await auto.check()
            let verified = try #require(auto.receipt)
            #expect(first.lastPathComponent.hasPrefix(verified.reference))
            await auto.check()
            #expect(attempts == 2 && auto.phase == .active)
            let previousCheck = auto.checkedAt
            try addUnit(in: session)
            await auto.check()
            #expect(auto.phase == .failed && auto.receipt == verified && auto.checkedAt == previousCheck)
            #expect(auto.pauseReason == .reconstruction)
            let pending = try #require(files(copies).first { $0 != first })
            auto.retry()
            await auto.check()
            let current = try #require(auto.receipt)
            #expect(pending.lastPathComponent.hasPrefix(current.reference))
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            #expect(attempts == 4 && auto.phase == .active)
            auto.stop()
        }
    }

    @Test(arguments: [true, false])
    func revocationDuringAutomaticRebuildCannotPublishAReceipt(stop: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let destination = try ModelContainer.inMemory(for: .franAlonso)
            weak var owner: CounterAutomaticBackupViewModel?
            var authorized = true
            let service = CounterBackupService(
                principal: "qa",
                authorized: { authorized },
                read: { snapshot },
                makeDestination: {
                    if stop {
                        owner?.stop()
                    } else {
                        authorized = false
                    }
                    return destination
                }
            )
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            owner = auto
            configure(auto, copies, keys)
            await auto.check()
            #expect(auto.phase == (stop ? .off : .denied))
            #expect(auto.receipt == nil && auto.checkedAt == nil)
            #expect(try CounterBackupSnapshot.read(from: destination, principal: "qa").products.isEmpty)
        }
    }

    @Test
    func aLaterReviewIsRememberedAcrossImportRoutesButNotAcrossSessions() async throws {
        try await withFolders { session, _, copies, keys in
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let report = try snapshot.report()
            let earlier = Date(timeIntervalSince1970: 1_790_640_000)
            let later = earlier.addingTimeInterval(60)
            let lookup = CounterTransferAction.trustedKey { _ in
                .lookup(reference: "AB12AB12") { _ in
                    .review(CounterTransferReview(date: later, report: report))
                }
            }
            let manual = CounterTransferAction.openCopy { url in
                .openKey(reference: nil) { _ in
                    .review(CounterTransferReview(date: url == copies ? earlier : later, report: report))
                }
            }
            let panel = CounterBackupViewModel(
                create: { throw CounterBackupFailure.invalid },
                importCopy: manual,
                lookupCopy: lookup
            )
            panel.startLookup()
            let byKey = try #require(panel.transfer)
            await select(keys, in: byKey)
            await select(copies, in: byKey)
            #expect(byKey.review?.date == later && !panel.isEarlierReview)
            panel.cancelWork()
            for file in [copies, copies, keys] {
                panel.startImport()
                let transfer = try #require(panel.transfer)
                await select(file, in: transfer)
                #expect(!panel.isEarlierReview)
                await select(keys, in: transfer)
                #expect(transfer.review != nil)
                #expect(panel.isEarlierReview == (file == copies))
                panel.endTransfer()
            }
            let fresh = CounterBackupViewModel(create: { throw CounterBackupFailure.invalid }, importCopy: manual)
            fresh.startImport()
            let next = try #require(fresh.transfer)
            await select(copies, in: next)
            await select(keys, in: next)
            #expect(next.review?.date == earlier && !fresh.isEarlierReview)
        }
    }

    @Test
    func stockChangeDuringRebuildKeepsTheWrittenPairUnconfirmed() async throws {
        try await withFolders { session, _, copies, keys in
            let container = session.composition.modelContainer
            var changed = false
            let service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: { try CounterBackupSnapshot.read(from: container, principal: "qa") },
                makeDestination: {
                    if !changed {
                        try addUnit(in: session)
                        changed = true
                    }
                    return try .inMemory(for: .franAlonso)
                }
            )
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            #expect(auto.phase == .failed && auto.receipt == nil && auto.pauseReason == nil)
            let pending = try #require(files(copies).first)
            auto.retry()
            await auto.check()
            let current = try #require(auto.receipt)
            #expect(!pending.lastPathComponent.hasPrefix(current.reference))
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            auto.stop()
        }
    }

    @Test(arguments: [true, false])
    func activeCloudDownloadResumesWithoutWritingAnotherPair(keyBlocked: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let marker = copies.deletingLastPathComponent().appending(component: "downloading")
            try Data([1]).write(to: marker)
            let service = try practiceService(session) { url in
                let busy = url.lastPathComponent.contains("-Key-") == keyBlocked
                    && FileManager.default.fileExists(atPath: marker.path())
                return CounterDownloadSignals(
                    ubiquitous: true,
                    status: busy ? .downloaded : .current,
                    conflict: false,
                    downloading: busy
                )
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            let id = try #require(auto.requestID)
            await auto.monitor(id) { throw CancellationError() }
            #expect(auto.requestID == id && !auto.needsAttention && auto.receipt == nil)
            let copy = try #require(files(copies).first)
            let key = try #require(files(keys).first)
            try FileManager.default.removeItem(at: marker)
            await auto.monitor(id) { throw CancellationError() }
            #expect(auto.phase == .active)
            #expect(auto.receipt?.reference == String(copy.lastPathComponent.prefix(8)))
            #expect(try files(copies) == [copy])
            #expect(try files(keys) == [key])
            auto.stop()
        }
    }

    @Test(arguments: [true, false])
    func conflictAfterReadingStopsBothRestoreRoutesAndAutomaticVerification(keyBlocked: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let marker = copies.deletingLastPathComponent().appending(component: "checked")
            let service = try practiceService(session) { url in
                guard url.lastPathComponent.contains("-Key-") == keyBlocked else { return CounterDownloadSignals() }
                let conflict = FileManager.default.fileExists(atPath: marker.path())
                try Data([1]).write(to: marker)
                return CounterDownloadSignals(
                    ubiquitous: true,
                    status: .current,
                    conflict: conflict,
                    downloading: conflict
                )
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            #expect(auto.phase == .failed && auto.requestID == nil && auto.receipt == nil)
            #expect(auto.pauseReason == .conflict)
            let copy = try #require(files(copies).first)
            let key = try #require(files(keys).first)
            let manual = CounterTransferViewModel(action: service.importCopy)
            let lookup = CounterTransferViewModel(action: service.lookupCopy)
            for route in [manual, lookup] {
                try FileManager.default.removeItem(at: marker)
                if route === manual {
                    await select(copy, in: route)
                    if keyBlocked {
                        await select(key, in: route)
                    }
                } else {
                    await select(key, in: route)
                    if !keyBlocked {
                        await select(copies, in: route)
                    }
                }
                #expect(route.failure == .conflict && !route.canRetryFolder && route.review == nil)
            }
            auto.stop()
        }
    }

    @Test(arguments: [true, false])
    func exportingAKeyRefusesParentAndChildFolders(keyInside: Bool) async throws {
        try await withFolders { _, model, copies, keys in
            let child = copies.appending(component: "child")
            try FileManager.default.createDirectory(at: child, withIntermediateDirectories: false)
            model.requestCreation()
            await model.perform()
            model.startExport()
            let transfer = try #require(model.transfer)
            await select(keyInside ? copies : child, in: transfer)
            await select(keyInside ? child : copies, in: transfer)
            #expect(transfer.failure == .sameFolder && transfer.step == .saveKey)
            #expect(try files(copies).count + files(child).count == 2)
            await select(keys, in: transfer)
            #expect(transfer.step == .saved)
            #expect(try files(keys).count == 1)
        }
    }

    @Test
    func waitingBudgetSurvivesForegroundChangesAndStopsAfterTwoRechecks() async throws {
        try await withFolders { _, _, copies, keys in
            let receipt = CounterBackupReceipt(date: Date(timeIntervalSince1970: 100), reference: "AB12AB12")
            var downloading = false
            var checks = 0
            let auto = CounterAutomaticBackupViewModel { _, _ in
                CounterBackupCheck {
                    checks += 1
                    if downloading {
                        throw CounterBackupFailure.downloading
                    }
                    return receipt
                }
            }
            let panel = CounterBackupViewModel(
                create: { throw CounterBackupFailure.invalid },
                importCopy: .openCopy { _ in throw CounterBackupFailure.invalid },
                automatic: auto
            )
            configure(auto, copies, keys)
            await auto.check()
            let checked = try #require(auto.checkedAt)
            let id = try #require(auto.requestID)
            downloading = true
            panel.startImport()
            await auto.monitor(id) { throw CancellationError() }
            #expect(auto.phase == .waiting && !auto.canCheckNow && auto.pauseID == nil)
            #expect(!panel.takeWaitAnnouncement())
            panel.endTransfer()
            #expect(panel.takeWaitAnnouncement())
            await auto.monitor(id) { throw CancellationError() }
            #expect(auto.phase == .waiting && !panel.takeWaitAnnouncement())
            await auto.monitor(id) { throw CancellationError() }
            #expect(auto.phase == .failed && auto.pauseReason == .download && auto.requestID == nil)
            #expect(auto.receipt == receipt && auto.checkedAt == checked && !panel.takeWaitAnnouncement())
            await auto.monitor(id) { throw CancellationError() }
            #expect(checks == 4)
            auto.retry()
            let next = try #require(auto.requestID)
            await auto.check()
            #expect(auto.phase == .waiting && panel.takeWaitAnnouncement())
            downloading = false
            await auto.check()
            #expect(auto.phase == .active)
            downloading = true
            await auto.check()
            await auto.check()
            #expect(auto.phase == .waiting && panel.takeWaitAnnouncement())
            auto.stop()
            await auto.monitor(next) { throw CancellationError() }
            #expect(checks == 8 && auto.phase == .off && auto.receipt == nil && !panel.takeWaitAnnouncement())
        }
    }

    @Test
    func uncertainOrFailedCloudSignalsCannotStartAnAutomaticWait() {
        var signals = CounterDownloadSignals(ubiquitous: true, conflict: false, downloading: true)
        #expect(throws: CounterBackupFailure.downloading) { try signals.requireReadable() }
        signals.failed = true
        #expect(throws: CounterBackupFailure.download) { try signals.requireReadable() }
        signals.conflict = true
        #expect(throws: CounterBackupFailure.conflict) { try signals.requireReadable() }
        signals.failed = false
        signals.conflict = nil
        #expect(throws: CounterBackupFailure.download) { try signals.requireReadable() }
        signals.conflict = false
        signals.ubiquitous = nil
        #expect(throws: CounterBackupFailure.download) { try signals.requireReadable() }
    }

    @Test
    func manualKeyWriteRechecksTheFirstFolderWhenItsPathIsReused() async throws {
        try await withFolders { _, model, copies, keys in
            model.requestCreation()
            await model.perform()
            model.startExport()
            let transfer = try #require(model.transfer)
            await select(copies, in: transfer)
            let moved = keys.appending(component: "moved")
            try FileManager.default.moveItem(at: copies, to: moved)
            try FileManager.default.createDirectory(at: copies, withIntermediateDirectories: false)
            await select(keys, in: transfer)
            #expect(transfer.failure == .unavailable && transfer.step == .saveKey)
            #expect(try files(keys).count == 1)
            #expect(try files(moved).count == 1)
        }
    }

    @Test(arguments: [true, false], [true, false])
    func mustReselectFirstFileAfterRemovalOrReplacement(keyFirst: Bool, removed: Bool) async throws {
        try await withFolders { _, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let receipt = try #require(auto.receipt)
            auto.stop()
            let key = try #require(files(keys).first)
            let copy = try #require(files(copies).first)
            let first = keyFirst ? key : copy
            let second = keyFirst ? copies : key
            if keyFirst {
                panel.startLookup()
            } else {
                panel.startImport()
            }
            let transfer = try #require(panel.transfer)
            await select(first, in: transfer)
            #expect(transfer.reference == receipt.reference)
            let original = try Data(contentsOf: first)
            if removed {
                try FileManager.default.removeItem(at: first)
            } else {
                try (original + Data([32])).write(to: first, options: .atomic)
            }
            await select(second, in: transfer)
            #expect(transfer.review == nil)
            #expect(transfer.failure == .changed)
            #expect(transfer.step == (keyFirst ? .trustedKey : .openCopy))
            #expect(transfer.reference == nil && !transfer.canRetryFolder)
            try original.write(to: first)
            await select(first, in: transfer)
            await select(second, in: transfer)
            #expect(transfer.review?.reference == receipt.reference)
        }
    }

    @Test(arguments: [true, false])
    func retryInFolderMustRecheckTheFirstKey(conflict: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let marker = copies.deletingLastPathComponent().appending(component: "blocked")
            let service = try practiceService(session) { url in
                guard let blocked = try? Data(contentsOf: marker) else { return CounterDownloadSignals() }
                let isKey = url.lastPathComponent.contains("-Key-")
                guard isKey == (blocked == Data([1])) else { return CounterDownloadSignals() }
                return CounterDownloadSignals(ubiquitous: true, status: .downloaded, conflict: isKey && conflict)
            }
            let receipt = try await service.automaticCheck(copies: copies, keys: keys).perform()
            let key = try #require(files(keys).first)
            let lookup = CounterTransferViewModel(action: service.lookupCopy)
            await select(key, in: lookup)
            try Data([0]).write(to: marker)
            await select(copies, in: lookup)
            #expect(lookup.canRetryFolder && lookup.reference == receipt.reference)
            try Data([1]).write(to: marker)
            lookup.retryInFolder()
            await lookup.perform()
            #expect(lookup.review == nil && lookup.step == .trustedKey)
            #expect(lookup.reference == nil && !lookup.canRetryFolder)
            #expect(lookup.failure == (conflict ? .conflict : .download))
            try FileManager.default.removeItem(at: marker)
            await select(key, in: lookup)
            await select(copies, in: lookup)
            #expect(lookup.review?.reference == receipt.reference)
        }
    }

    @Test
    func substitutionOfKeyDuringArchiveCheckPausesWithoutDuplicatingPendingPair() async throws {
        try await withFolders { session, _, copies, keys in
            let marker = copies.deletingLastPathComponent().appending(component: "keep")
            let service = CounterBackupService(
                principal: "qa",
                authorized: { true },
                read: { try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa") },
                makeDestination: { try .inMemory(for: .franAlonso) }
            )
            let schedule = CounterBackupSchedule(
                service: service,
                copies: copies,
                keys: keys,
                inspectUpload: { url in
                    guard url.lastPathComponent.contains("-Fran-") else { return .unknown }
                    let code = String(url.lastPathComponent.prefix(8))
                    let key = keys.appending(component: code + "-Key-DEMO.bin")
                    if let skip = try? Data(contentsOf: marker), skip != Data(code.utf8),
                       let data = try? Data(contentsOf: key) {
                        try? (data + Data([32])).write(to: key, options: .atomic)
                    }
                    return .unknown
                }
            )
            let auto = CounterAutomaticBackupViewModel { _, _ in
                CounterBackupCheck(cancel: schedule.cancel, perform: schedule.check)
            }
            configure(auto, copies, keys)
            await auto.check()
            let first = try #require(auto.receipt)
            try Data(first.reference.utf8).write(to: marker)
            try addUnit(in: session)
            auto.checkNow()
            await auto.check()
            #expect(auto.phase == .failed && auto.receipt == first)
            #expect(auto.pauseReason == .keyChanged)
            let pending = try #require(files(keys).first { !$0.lastPathComponent.hasPrefix(first.reference) })
            let changed = try Data(contentsOf: pending)
            #expect(changed.last == 32)
            try changed.dropLast().write(to: pending)
            try FileManager.default.removeItem(at: marker)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .active)
            #expect(auto.receipt?.reference == String(pending.lastPathComponent.prefix(8)))
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            auto.stop()
        }
    }

    @Test(arguments: [true, false])
    func revocationDuringKeyRecheckTakesPriorityOverProviderError(conflict: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let root = copies.deletingLastPathComponent()
            let revoke = root.appending(component: "revoke")
            let denied = root.appending(component: "denied")
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            var builds = 0
            let service = CounterBackupService(
                principal: "qa",
                authorized: { !FileManager.default.fileExists(atPath: denied.path()) },
                read: { snapshot },
                makeDestination: {
                    builds += 1
                    return try .inMemory(for: .franAlonso)
                },
                inspectDownload: { url in
                    if url.lastPathComponent.contains("-Key-"), FileManager.default.fileExists(atPath: revoke.path()) {
                        try Data([1]).write(to: denied)
                        if conflict {
                            throw CounterBackupFailure.conflict
                        }
                    }
                    return CounterDownloadSignals()
                }
            )
            _ = try await service.automaticCheck(copies: copies, keys: keys).perform()
            let lookup = CounterTransferViewModel(action: service.lookupCopy)
            let key = try #require(files(keys).first)
            await select(key, in: lookup)
            try Data([1]).write(to: revoke)
            await select(copies, in: lookup)
            #expect(lookup.step == .denied && lookup.review == nil && lookup.failure == nil)
            #expect(lookup.reference == nil && !lookup.canRetryFolder)
            #expect(builds == 1)
        }
    }

    @Test
    func refreshesKeySignalsWithoutWritingOrReplayingAnAnnouncement() async throws {
        try await withFolders { session, _, copies, keys in
            let marker = copies.deletingLastPathComponent().appending(component: "key-inspected")
            let service = try practiceService(session) { _ in CounterDownloadSignals() }
            let schedule = CounterBackupSchedule(
                service: service,
                copies: copies,
                keys: keys,
                inspectUpload: { url in
                    guard url.lastPathComponent.contains("-Key-") else { return .reported }
                    guard let signal = try? Data(contentsOf: marker) else { return .pending }
                    if signal == Data([1]) {
                        return .problem
                    }
                    return signal == Data([2]) ? .reported : .unknown
                }
            )
            let auto = CounterAutomaticBackupViewModel { _, _ in
                CounterBackupCheck(cancel: schedule.cancel, perform: schedule.check)
            }
            let panel = CounterBackupViewModel(create: service.capture, lookupCopy: service.lookupCopy, automatic: auto)
            configure(auto, copies, keys)
            await auto.check()
            let first = try #require(auto.receipt)
            #expect(first.upload == .reported)
            #expect(first.keyUpload == .pending)
            #expect(panel.takeUploadAnnouncement()?.keyState == .pending)
            panel.startLookup()
            try Data([1]).write(to: marker)
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            panel.endTransfer()
            #expect(panel.takeUploadAnnouncement()?.keyState == .problem)
            #expect(auto.receipt?.upload == .reported)
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            try Data([2]).write(to: marker)
            await auto.check()
            #expect(panel.takeUploadAnnouncement()?.keyState == .reported)
            try Data([3]).write(to: marker)
            await auto.check()
            #expect(panel.takeUploadAnnouncement()?.keyState == .unknown)
            #expect(auto.receipt?.reference == first.reference)
            #expect(try files(copies).count == 1)
            #expect(try files(keys).count == 1)
            auto.stop()
        }
    }

    @Test
    func lookupCanReadARenamedCopyFromAnIndividualFileGrant() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let wrong = try #require(files(copies).first)
            try addUnit(in: session)
            await auto.check()
            let receipt = try #require(auto.receipt)
            auto.stop()
            let key = try #require(files(keys).first { $0.lastPathComponent.hasPrefix(receipt.reference) })
            let copy = try #require(files(copies).first { $0.lastPathComponent.hasPrefix(receipt.reference) })
            let renamed = copies.appending(component: "renamed.bin")
            try FileManager.default.moveItem(at: copy, to: renamed)
            panel.startLookup()
            let transfer = try #require(panel.transfer)
            await select(key, in: transfer)
            await select(copies, in: transfer)
            #expect(transfer.failure == .unavailable)
            transfer.switchLookupMode()
            #expect(transfer.step == .copyFile && !transfer.selectsFolder && transfer.failure == nil)
            transfer.choose()
            transfer.switchLookupMode()
            transfer.cancelPicker()
            #expect(transfer.step == .copyFile && transfer.reference == receipt.reference)
            await select(wrong, in: transfer)
            #expect(transfer.review == nil && transfer.failure == .unavailable)
            await select(renamed, in: transfer)
            #expect(transfer.review?.reference == receipt.reference)
            #expect(transfer.review?.report.stock.map(\.units).sorted() == [2, 9])
        }
    }

    @Test(arguments: [true, false])
    func explicitCopyRechecksTheKeyAndTheSession(revoke: Bool) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let key = try #require(files(keys).first)
            let copy = try #require(files(copies).first)
            auto.stop()
            panel.startLookup()
            let transfer = try #require(panel.transfer)
            await select(key, in: transfer)
            transfer.switchLookupMode()
            transfer.choose()
            if revoke {
                await session.signOut()
            } else {
                let data = try Data(contentsOf: key)
                try (data + Data([32])).write(to: key, options: .atomic)
            }
            transfer.selected(.success([copy]))
            transfer.switchLookupMode()
            await transfer.perform()
            #expect(transfer.review == nil && transfer.reference == nil)
            #expect(transfer.step == (revoke ? .denied : .trustedKey))
            if !revoke {
                #expect(transfer.failure == .changed)
                await select(key, in: transfer)
                #expect(transfer.step == .copyFolder)
            }
        }
    }

    @Test
    func switchingPickerDropsThePreviousRetryAndKeepsDownloadErrorsSeparate() async throws {
        try await withFolders { session, _, copies, keys in
            let marker = copies.deletingLastPathComponent().appending(component: "pending")
            let service = try practiceService(session) { url in
                guard FileManager.default.fileExists(atPath: marker.path()),
                      url.lastPathComponent.contains("-Fran-") else { return CounterDownloadSignals() }
                return CounterDownloadSignals(ubiquitous: true, status: .downloaded, conflict: false)
            }
            let receipt = try await service.automaticCheck(copies: copies, keys: keys).perform()
            let key = try #require(files(keys).first)
            let copy = try #require(files(copies).first)
            let lookup = CounterTransferViewModel(action: service.lookupCopy)
            await select(key, in: lookup)
            try Data([1]).write(to: marker)
            await select(copies, in: lookup)
            try #require(lookup.canRetryFolder)
            lookup.switchLookupMode()
            lookup.retryInFolder()
            #expect(lookup.requestID == nil && !lookup.canRetryFolder)
            await select(copy, in: lookup)
            #expect(lookup.failure == .download && !lookup.canRetryFolder)
            lookup.switchLookupMode()
            #expect(lookup.failure == nil && !lookup.canRetryFolder && lookup.selectsFolder)
            try FileManager.default.removeItem(at: marker)
            await select(copies, in: lookup)
            #expect(lookup.review?.reference == receipt.reference)
        }
    }

    @Test(arguments: [true, false])
    func independentlyHeldProofRejectsAValidEarlierPairBeforeReview(byFile: Bool) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let oldKey = try #require(files(keys).first)
            let oldCopy = try #require(files(copies).first)
            try addUnit(in: session)
            await auto.check()
            let latest = try #require(auto.receipt)
            let proof = try await exportProof(panel, beside: copies)
            auto.stop()
            let key = try #require(files(keys).first { $0 != oldKey })
            let copy = try #require(files(copies).first { $0 != oldCopy })
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            try #require(transfer.step == .openProof)
            await select(proof, in: transfer)
            #expect(transfer.reference == latest.reference)
            await select(oldKey, in: transfer)
            #expect(transfer.failure == .proofMismatch && transfer.review == nil)
            await select(key, in: transfer)
            try #require(transfer.step == .copyFolder && transfer.requiresProof)
            if byFile {
                transfer.switchLookupMode()
                await select(oldCopy, in: transfer)
                #expect(transfer.failure == .proofMismatch && transfer.review == nil)
            }
            await select(byFile ? copy : copies, in: transfer)
            #expect(transfer.review?.matchedProof == true)
            #expect(transfer.review?.report.stock.map(\.units).sorted() == [2, 9])
        }
    }

    private func exportProof(_ panel: CounterBackupViewModel, beside copies: URL) async throws -> URL {
        let folder = copies.deletingLastPathComponent().appending(component: "proofs", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        panel.startProofExport()
        let transfer = try #require(panel.transfer)
        try #require(transfer.step == .saveProof && transfer.selectsFolder)
        await select(folder, in: transfer)
        try #require(transfer.step == .proofSaved)
        panel.endTransfer()
        return try #require(files(folder).first)
    }

    @Test
    func exportingARecordRequiresThreeIndependentFoldersAndTheSameCheckpoint() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let first = try #require(auto.receipt)
            panel.startProofExport()
            let transfer = try #require(panel.transfer)
            let nested = keys.appending(component: "inside", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: false)
            for unsafe in [copies, keys, copies.deletingLastPathComponent(), nested] {
                await select(unsafe, in: transfer)
                #expect(transfer.failure == .sameFolder)
            }
            #expect(try files(nested).isEmpty)
            let safe = copies.deletingLastPathComponent().appending(component: "other", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: safe, withIntermediateDirectories: false)
            transfer.choose()
            try addUnit(in: session)
            await auto.check()
            transfer.selected(.success([safe]))
            await transfer.perform()
            #expect(transfer.failure == .staleProof && transfer.proofReceipt == first)
            #expect(try files(safe).isEmpty)
            panel.endTransfer()
            let proof = try await exportProof(panel, beside: copies)
            let bytes = try Data(contentsOf: proof)
            let fields = try #require(JSONSerialization.jsonObject(with: bytes) as? [String: Any])
            #expect(Set(fields.keys) == ["version", "checkpoint", "digest"])
            panel.startProofExport()
            let repeatSave = try #require(panel.transfer)
            await select(proof.deletingLastPathComponent(), in: repeatSave)
            #expect(repeatSave.step == .proofSaved)
            #expect(try files(proof.deletingLastPathComponent()).count == 2)
            #expect(try Data(contentsOf: proof) == bytes)
            auto.stop()
        }
    }

    @Test
    func checkedLookupComparesTheEntireIdentifierAndEncryptedContent() async throws {
        try await withFolders { _, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let key = try #require(files(keys).first)
            let proof = try await exportProof(panel, beside: copies)
            auto.stop()
            typealias Proof = CounterTransferFiles.Proof
            let original = try JSONDecoder().decode(Proof.self, from: Data(contentsOf: proof))
            var uuid = original.checkpoint.uuid
            uuid.15 ^= 1
            let other = Proof(version: 1, checkpoint: UUID(uuid: uuid), digest: original.digest)
            try #require(other.reference == original.reference)
            try JSONEncoder().encode(other).write(to: proof)
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            await select(proof, in: transfer)
            await select(key, in: transfer)
            #expect(transfer.failure == .proofMismatch && transfer.step == .trustedKey)
            panel.endTransfer()
            var digest = original.digest
            digest[31] ^= 1
            let wrong = Proof(version: 1, checkpoint: original.checkpoint, digest: digest)
            try JSONEncoder().encode(wrong).write(to: proof)
            panel.startCheckedLookup()
            let mismatch = try #require(panel.transfer)
            await select(proof, in: mismatch)
            await select(key, in: mismatch)
            await select(copies, in: mismatch)
            #expect(mismatch.failure == .proofMismatch && mismatch.review == nil)
        }
    }

    @Test(arguments: [true, false])
    func lostOrReplacedRecordRestartsAtTheFirstStep(changeKey: Bool) async throws {
        try await withFolders { _, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let key = try #require(files(keys).first)
            let proof = try await exportProof(panel, beside: copies)
            auto.stop()
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            await select(proof, in: transfer)
            await select(key, in: transfer)
            let target = changeKey ? key : proof
            let saved = try Data(contentsOf: target)
            try (saved + Data([32])).write(to: target)
            await select(copies, in: transfer)
            #expect(transfer.failure == .changed && transfer.step == .openProof && transfer.review == nil)
            try saved.write(to: target)
            await select(proof, in: transfer)
            await select(key, in: transfer)
            try FileManager.default.removeItem(at: target)
            transfer.switchLookupMode()
            let file = try #require(files(copies).first)
            await select(file, in: transfer)
            #expect(transfer.step == .openProof && transfer.failure == .changed && transfer.reference == nil)
            try saved.write(to: target)
            await select(proof, in: transfer)
            await select(key, in: transfer)
            await select(copies, in: transfer)
            #expect(transfer.review?.matchedProof == true)
        }
    }

    @Test
    func invalidRecordsCancellationAndRevocationDoNotDowngradeToPlainLookup() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let key = try #require(files(keys).first)
            let proof = try await exportProof(panel, beside: copies)
            let bytes = try Data(contentsOf: proof)
            let decoded = try JSONDecoder().decode(CounterTransferFiles.Proof.self, from: bytes)
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            for record in [
                CounterTransferFiles.Proof(version: 2, checkpoint: decoded.checkpoint, digest: decoded.digest),
                CounterTransferFiles.Proof(version: 1, checkpoint: decoded.checkpoint, digest: Data())
            ] {
                try JSONEncoder().encode(record).write(to: proof)
                await select(proof, in: transfer)
                #expect(transfer.failure == .unavailable && transfer.step == .openProof)
            }
            try (bytes + Data(repeating: 32, count: 1024)).write(to: proof)
            await select(proof, in: transfer)
            #expect(transfer.failure == .unavailable && transfer.step == .openProof)
            try bytes.write(to: proof)
            await select(proof, in: transfer)
            transfer.choose()
            transfer.cancelPicker()
            panel.startLookup()
            #expect(panel.transfer === transfer && transfer.requiresProof)
            await select(key, in: transfer)
            await session.signOut()
            await select(copies, in: transfer)
            #expect(transfer.review == nil && transfer.step == .denied)
            panel.endTransfer()
            panel.startCheckedLookup()
            #expect(panel.transfer == nil && panel.status == .denied)
        }
    }

    @Test(arguments: [true, false])
    func stopOrSignOutDuringProofPickerPreventsWriting(stop: Bool) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let folder = copies.deletingLastPathComponent().appending(component: "proof", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
            panel.startProofExport()
            let transfer = try #require(panel.transfer)
            transfer.choose()
            if stop {
                auto.stop()
            } else {
                await session.signOut()
            }
            transfer.selected(.success([folder]))
            await transfer.perform()
            #expect(transfer.step != .proofSaved)
            #expect(try files(folder).isEmpty)
        }
    }

    @Test(arguments: [true, false])
    func folderRetryRechecksTheRecordForChangesAndConflicts(conflict: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let root = copies.deletingLastPathComponent()
            let pending = root.appending(component: "pending")
            let blocked = root.appending(component: "blocked")
            let service = try practiceService(session) { url in
                if url.lastPathComponent.contains("-Fran-"), FileManager.default.fileExists(atPath: pending.path()) {
                    return CounterDownloadSignals(ubiquitous: true, status: .downloaded, conflict: false)
                }
                if url.lastPathComponent.contains("-Check-"), FileManager.default.fileExists(atPath: blocked.path()) {
                    return CounterDownloadSignals(ubiquitous: true, status: .current, conflict: true)
                }
                return CounterDownloadSignals()
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            let panel = CounterBackupViewModel(
                create: service.capture,
                checkedLookup: service.checkedLookup,
                automatic: auto
            )
            configure(auto, copies, keys)
            await auto.check()
            let proof = try await exportProof(panel, beside: copies)
            auto.stop()
            let key = try #require(files(keys).first)
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            await select(proof, in: transfer)
            await select(key, in: transfer)
            try Data([1]).write(to: pending)
            await select(copies, in: transfer)
            try #require(transfer.canRetryFolder)
            try FileManager.default.removeItem(at: pending)
            if conflict {
                try Data([1]).write(to: blocked)
            } else {
                try FileManager.default.removeItem(at: proof)
            }
            transfer.retryInFolder()
            await transfer.perform()
            #expect(transfer.step == .openProof && transfer.review == nil && !transfer.canRetryFolder)
            #expect(transfer.failure == (conflict ? .conflict : .changed))
        }
    }

    @Test
    func automaticRecordsFollowEachNewPairAndOpenOnAnotherInstallation() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let folder = try recordFolder(beside: copies)
            auto.chooseRecords()
            auto.cancelPicker()
            auto.selected(.success([folder]))
            await auto.check()
            #expect(try files(folder).isEmpty)
            try #require(auto.recordState == .off)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            let pending = auto.panelState
            await auto.check()
            try #require(auto.recordState == .verified)
            #expect(auto.panelState.showsNewRecord(after: pending))
            let verified = auto.panelState
            let first = try #require(files(folder).first)
            let firstKey = try #require(files(keys).first)
            let original = try Data(contentsOf: first)
            await auto.check()
            #expect(try files(folder).count == 1)
            #expect(!auto.panelState.showsNewRecord(after: verified))
            try addUnit(in: session)
            await auto.check()
            #expect(!auto.panelState.showsNewRecord(after: verified))
            let latest = try #require(files(folder).first { $0 != first })
            let latestKey = try #require(files(keys).first { $0 != firstKey })
            #expect(try files(folder).count == 2)
            #expect(try Data(contentsOf: first) == original)
            auto.stop()
            await session.signOut()
            let destination = try await DemoTestSession.make(configuration: .counter)
            defer { destination.observation.cancel() }
            let target = try #require(destination.composition.dependencies.makeCounterBackup?())
            target.startCheckedLookup()
            let transfer = try #require(target.transfer)
            await select(latest, in: transfer)
            await select(firstKey, in: transfer)
            #expect(transfer.failure == .proofMismatch && transfer.review == nil)
            await select(latestKey, in: transfer)
            await select(copies, in: transfer)
            #expect(transfer.review?.matchedProof == true)
            #expect(transfer.review?.report.stock.map(\.units).sorted() == [2, 9])
        }
    }

    private func recordFolder(beside copies: URL) throws -> URL {
        let folder = copies.deletingLastPathComponent().appending(component: "records", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        return folder
    }

    @Test
    func recordFolderCanBeCorrectedAndStoppedWithoutInterruptingThePair() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let folder = try recordFolder(beside: copies)
            let nested = keys.appending(component: "inside", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: false)
            for unsafe in [copies, keys, nested, copies.deletingLastPathComponent()] {
                auto.chooseRecords()
                auto.selected(.success([unsafe]))
                await auto.check()
                #expect(auto.phase == .active && auto.recordState == .overlap && auto.recordAttention)
                #expect(try files(copies).count == 1)
            }
            auto.chooseRecords()
            panel.cancelWork()
            auto.selected(.success([folder]))
            #expect(auto.recordState == .overlap && !auto.showsPicker)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            #expect(auto.recordState == .verified && !auto.needsAttention)
            auto.stopRecords()
            try addUnit(in: session)
            await auto.check()
            #expect(auto.phase == .active && auto.recordState == .off)
            #expect(try files(copies).count == 2)
            #expect(try files(folder).count == 1)
            auto.stop()
            #expect(!auto.canChooseRecords)
        }
    }

    @Test(arguments: [true, false])
    func aMissingOrChangedRecordAlertsOnceAndNeverBlocksNewPairs(missing: Bool) async throws {
        try await withFolders { session, panel, copies, keys in
            let shell = AppShellViewModel(profile: .counter)
            shell.presentBackup { panel }
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let folder = try recordFolder(beside: copies)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            let proof = try #require(files(folder).first)
            if missing {
                try FileManager.default.removeItem(at: proof)
            } else {
                try Data([1]).write(to: proof)
            }
            panel.startImport()
            await auto.check()
            #expect(auto.recordState == .unavailable && auto.phase == .active)
            #expect(!shell.takePauseAnnouncement())
            panel.endTransfer()
            #expect(shell.takePauseAnnouncement())
            let id = try #require(auto.pauseID)
            try addUnit(in: session)
            await auto.check()
            #expect(auto.pauseID == id && !shell.takePauseAnnouncement())
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            if missing {
                #expect(try files(folder).isEmpty)
            } else {
                #expect(try Data(contentsOf: proof) == Data([1]))
            }
            let key = try #require(files(keys).first { $0.lastPathComponent.hasPrefix(auto.receipt?.reference ?? "") })
            try FileManager.default.removeItem(at: key)
            await auto.check()
            #expect(auto.phase == .failed && auto.needsAttention && !auto.recordAttention)
            #expect(auto.pauseID != id)
            auto.stop()
            #expect(auto.recordState == .off && auto.pauseID == nil)
        }
    }

    @Test
    func replacedRecordDirectoryCannotReceiveNewVersions() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let folder = try recordFolder(beside: copies)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            let old = folder.deletingLastPathComponent().appending(component: "old", directoryHint: .isDirectory)
            try FileManager.default.moveItem(at: folder, to: old)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
            try addUnit(in: session)
            await auto.check()
            #expect(auto.recordState == .unavailable && auto.phase == .active)
            #expect(try files(copies).count == 2)
            #expect(try files(folder).isEmpty)
            #expect(try files(old).count == 1)
            auto.stop()
        }
    }

    @Test
    func interruptedRecordReadBackResumesOnceAndConflictsPauseOnlyRecords() async throws {
        try await withFolders { session, _, copies, keys in
            let root = copies.deletingLastPathComponent()
            let interrupted = root.appending(component: "cancel")
            let blocked = root.appending(component: "conflict")
            let service = try practiceService(session) { url in
                guard url.lastPathComponent.contains("-Check-") else { return CounterDownloadSignals() }
                if FileManager.default.fileExists(atPath: interrupted.path()) {
                    throw CancellationError()
                }
                if FileManager.default.fileExists(atPath: blocked.path()) {
                    return CounterDownloadSignals(ubiquitous: true, status: .current, conflict: true)
                }
                return CounterDownloadSignals()
            }
            let folder = try recordFolder(beside: copies)
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            configure(auto, copies, keys)
            await auto.check()
            let receipt = try #require(auto.receipt)
            try Data([1]).write(to: interrupted)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            #expect(auto.recordState == .unavailable && auto.phase == .active)
            #expect(auto.receipt == receipt && auto.requestID != nil)
            let url = try #require(files(folder).first)
            let saved = try Data(contentsOf: url)
            try FileManager.default.removeItem(at: interrupted)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            #expect(auto.recordState == .verified && auto.receipt == receipt)
            #expect(try files(folder).count == 1)
            try Data([1]).write(to: blocked)
            await auto.check()
            #expect(auto.recordState == .conflict && auto.phase == .active)
            try FileManager.default.removeItem(at: blocked)
            await auto.check()
            #expect(auto.recordState == .conflict)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            #expect(auto.recordState == .verified && auto.receipt == receipt)
            #expect(try files(folder).count == 1)
            #expect(try Data(contentsOf: url) == saved)
        }
    }

    @Test(arguments: [true, false])
    func revocationOrStopBeforeRecordCheckReleasesTheSelection(revoke: Bool) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let folder = try recordFolder(beside: copies)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            if revoke {
                await session.signOut()
            } else {
                auto.stop()
            }
            await auto.check()
            #expect(auto.phase == (revoke ? .denied : .off))
            #expect(auto.receipt == nil && auto.recordState == .off)
            #expect(try files(folder).isEmpty)
        }
    }

    @Test(arguments: [true, false])
    func choosingRecordsWhileThePairIsBeingWrittenKeepsTheSameMonitor(fail: Bool) async throws {
        let folder = FileManager.default.temporaryDirectory
        let (entered, signal) = AsyncStream<Void>.makeStream()
        let (resume, gate) = AsyncStream<Void>.makeStream()
        var calls = 0
        var recorded: CounterBackupReceipt?
        let first = CounterBackupReceipt(date: .distantPast, reference: "AB12AB12")
        let next = CounterBackupReceipt(date: .distantFuture, reference: "CD34CD34")
        let auto = CounterAutomaticBackupViewModel { _, _ in
            CounterBackupCheck(
                makeRecords: { _ in
                    CounterRecordCheck { receipt in
                        recorded = receipt
                        return .unknown
                    }
                },
                perform: {
                    calls += 1
                    if calls == 1 {
                        return first
                    }
                    signal.finish()
                    var wait = resume.makeAsyncIterator()
                    _ = await wait.next()
                    if fail {
                        throw CounterBackupFailure.keyChanged
                    }
                    return next
                }
            )
        }
        configure(auto, folder, folder)
        await auto.check()
        let original = try #require(auto.requestID)
        auto.chooseRecords()
        let periodic = Task { await auto.check() }
        var ready = entered.makeAsyncIterator()
        _ = await ready.next()
        auto.selected(.success([folder]))
        #expect(auto.requestID == original)
        gate.finish()
        await periodic.value
        #expect(calls == 2)
        if fail {
            #expect(auto.phase == .failed && auto.pauseReason == .keyChanged)
            #expect(auto.receipt == first && recorded == nil)
        } else {
            #expect(auto.phase == .active && auto.recordState == .verified)
            #expect(auto.receipt == next && recorded == next)
        }
        auto.stop()
    }

    @Test
    func recordSelectsOneKeyFromItsFolderWithoutRetypingAReference() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let folder = try recordFolder(beside: copies)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            let earlier = try #require(files(folder).first)
            try addUnit(in: session)
            await auto.check()
            let latest = try #require(files(folder).first { $0 != earlier })
            auto.stop()
            for (record, expected) in [(earlier, 8), (latest, 9)] {
                panel.startCheckedLookup()
                let lookup = try #require(panel.transfer)
                await select(record, in: lookup)
                #expect(lookup.step == .trustedKey && !lookup.selectsFolder)
                lookup.switchKeyMode()
                #expect(lookup.step == .keyFolder && lookup.selectsFolder)
                await select(keys, in: lookup)
                try #require(lookup.step == .copyFolder && lookup.requiresProof)
                await select(copies, in: lookup)
                #expect(lookup.review?.matchedProof == true)
                #expect(lookup.review?.report.stock.map(\.units).sorted() == [2, expected])
                panel.endTransfer()
            }
        }
    }

    @Test
    func changingOnlyTheRecordUploadRefreshesTheNoticeWithoutWritingAnotherFile() async throws {
        try await withFolders { session, _, copies, keys in
            let folder = try recordFolder(beside: copies)
            let marker = copies.deletingLastPathComponent().appending(component: "signal")
            let service = try practiceService(session) { _ in CounterDownloadSignals() }
            let schedule = CounterBackupSchedule(service: service, copies: copies, keys: keys) { url in
                guard url.lastPathComponent.contains("-Check-") else { return .reported }
                switch try? Data(contentsOf: marker).first {
                case 1: return .pending
                case 2: return .reported
                case 3: return .problem
                default: return .unknown
                }
            }
            let auto = CounterAutomaticBackupViewModel { _, _ in
                CounterBackupCheck(cancel: schedule.cancel, makeRecords: schedule.records, perform: schedule.check)
            }
            let panel = CounterBackupViewModel(create: service.capture, importCopy: service.importCopy, automatic: auto)
            configure(auto, copies, keys)
            await auto.check()
            let first = try #require(auto.receipt)
            #expect(panel.takeUploadAnnouncement()?.recordUpload == nil)
            auto.chooseRecords()
            auto.selected(.success([folder]))
            await auto.check()
            #expect(panel.takeUploadAnnouncement()?.recordUpload == .unknown)
            panel.startImport()
            try Data([1]).write(to: marker)
            await auto.check()
            #expect(auto.recordUpload == .pending && panel.takeUploadAnnouncement() == nil)
            try Data([2]).write(to: marker)
            await auto.check()
            panel.endTransfer()
            #expect(panel.takeUploadAnnouncement()?.recordUpload == .reported)
            await auto.check()
            #expect(panel.takeUploadAnnouncement() == nil)
            try Data([3]).write(to: marker)
            await auto.check()
            #expect(panel.takeUploadAnnouncement()?.recordUpload == .problem)
            #expect(auto.receipt == first && auto.recordState == .verified)
            #expect(try files(folder).count == 1)
            auto.stopRecords()
            #expect(auto.recordUpload == nil && panel.uploadNotice?.recordUpload == nil)
            #expect(panel.takeUploadAnnouncement() == nil)
            auto.stop()
        }
    }

    @Test(arguments: [true, false])
    func retryAfterDownloadChecksTheKeyFolderIdentityAndKeyBytes(replaceFolder: Bool) async throws {
        try await withFolders { session, _, copies, keys in
            let root = copies.deletingLastPathComponent()
            let pending = root.appending(component: "pending")
            let service = try practiceService(session) { url in
                if url.lastPathComponent.contains("-Fran-"), FileManager.default.fileExists(atPath: pending.path()) {
                    return CounterDownloadSignals(ubiquitous: true, status: .downloaded, conflict: false)
                }
                return CounterDownloadSignals()
            }
            let panel = CounterBackupViewModel(
                create: service.capture,
                checkedLookup: service.checkedLookup,
                automatic: CounterAutomaticBackupViewModel(make: service.automaticCheck)
            )
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let proof = try await exportProof(panel, beside: copies)
            let key = try #require(files(keys).first)
            auto.stop()
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            await select(proof, in: transfer)
            transfer.switchKeyMode()
            await select(keys, in: transfer)
            try Data([1]).write(to: pending)
            await select(copies, in: transfer)
            try #require(transfer.canRetryFolder)
            let data = try Data(contentsOf: key)
            if replaceFolder {
                let old = root.appending(component: "old", directoryHint: .isDirectory)
                try FileManager.default.moveItem(at: keys, to: old)
                try FileManager.default.createDirectory(at: keys, withIntermediateDirectories: false)
                try data.write(to: key)
            } else {
                try (data + Data([32])).write(to: key)
            }
            try FileManager.default.removeItem(at: pending)
            transfer.retryInFolder()
            await transfer.perform()
            #expect(transfer.step == .openProof && transfer.failure == .changed)
            #expect(transfer.review == nil && !transfer.canRetryFolder && transfer.reference == nil)
            await select(proof, in: transfer)
            #expect(transfer.step == .trustedKey && !transfer.selectsFolder)
            await select(key, in: transfer)
            await select(copies, in: transfer)
            #expect(transfer.review?.matchedProof == true)
        }
    }

    @Test
    func renamingAKeyRequiresExplicitFileSelectionEvenWhenTheFolderContainsAnotherKey() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let first = try #require(files(keys).first)
            try addUnit(in: session)
            await auto.check()
            let latest = try #require(files(keys).first { $0 != first })
            let proof = try await exportProof(panel, beside: copies)
            auto.stop()
            let renamed = keys.appending(component: "renamed.bin")
            try FileManager.default.moveItem(at: latest, to: renamed)
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            await select(proof, in: transfer)
            transfer.switchKeyMode()
            transfer.choose()
            transfer.switchKeyMode()
            transfer.cancelPicker()
            #expect(transfer.step == .keyFolder)
            await select(keys, in: transfer)
            #expect(transfer.failure == .unavailable && transfer.review == nil)
            try FileManager.default.copyItem(at: first, to: latest)
            await select(keys, in: transfer)
            #expect(transfer.failure == .proofMismatch && transfer.step == .keyFolder)
            transfer.switchKeyMode()
            #expect(transfer.failure == nil && transfer.step == .trustedKey)
            await select(renamed, in: transfer)
            await select(copies, in: transfer)
            #expect(transfer.review?.matchedProof == true)
            #expect(transfer.review?.report.stock.map(\.units).sorted() == [2, 9])
        }
    }

    @Test
    func folderKeyDownloadAndConflictNeverSkipTheRecordCheck() async throws {
        try await withFolders { session, _, copies, keys in
            let marker = copies.deletingLastPathComponent().appending(component: "state")
            let service = try practiceService(session) { url in
                guard url.lastPathComponent.contains("-Key-") else { return CounterDownloadSignals() }
                switch try? Data(contentsOf: marker).first {
                case 1: return CounterDownloadSignals(ubiquitous: true, status: .downloaded, conflict: false)
                case 2: return CounterDownloadSignals(ubiquitous: true, status: .current, conflict: true)
                default: return CounterDownloadSignals()
                }
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            let panel = CounterBackupViewModel(
                create: service.capture,
                checkedLookup: service.checkedLookup,
                automatic: auto
            )
            configure(auto, copies, keys)
            await auto.check()
            let proof = try await exportProof(panel, beside: copies)
            auto.stop()
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            await select(proof, in: transfer)
            transfer.switchKeyMode()
            try Data([1]).write(to: marker)
            await select(keys, in: transfer)
            #expect(transfer.failure == .download && transfer.step == .keyFolder && !transfer.canRetryFolder)
            try Data([2]).write(to: marker)
            await select(keys, in: transfer)
            #expect(transfer.failure == .conflict && transfer.step == .keyFolder)
            try FileManager.default.removeItem(at: marker)
            await select(keys, in: transfer)
            try #require(transfer.step == .copyFolder)
            transfer.switchLookupMode()
            let copy = try #require(files(copies).first)
            try FileManager.default.removeItem(at: proof)
            await select(copy, in: transfer)
            #expect(transfer.step == .openProof && transfer.failure == .changed && transfer.review == nil)
        }
    }

    @Test
    func keyFolderCannotSurviveRevocationOrBypassTheRecord() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let proof = try await exportProof(panel, beside: copies)
            auto.stop()
            panel.startLookup()
            let plain = try #require(panel.transfer)
            plain.switchKeyMode()
            #expect(plain.step == .trustedKey && !plain.selectsFolder)
            panel.endTransfer()
            panel.startCheckedLookup()
            let checked = try #require(panel.transfer)
            await select(proof, in: checked)
            checked.switchKeyMode()
            await select(keys, in: checked)
            try #require(checked.step == .copyFolder)
            await session.signOut()
            await select(copies, in: checked)
            #expect(checked.step == .denied && checked.review == nil && checked.reference == nil)
        }
    }

    @Test
    func reopeningTheSameCounterAdoptsOnlyTheCheckedPairBeforeBackingUpNewChanges() async throws {
        try await withFolders { firstSession, first, copies, keys in
            let previous = try #require(first.automatic)
            configure(previous, copies, keys)
            await previous.check()
            let receipt = try #require(previous.receipt)
            let proof = try await exportProof(first, beside: copies)
            previous.stop()
            await firstSession.signOut()

            let next = try await DemoTestSession.make(configuration: .counter)
            defer { next.observation.cancel() }
            let panel = try #require(next.composition.dependencies.makeCounterBackup?())
            let auto = try #require(panel.automatic)
            try await reviewFolders(panel, proof: proof, keys: keys, copies: copies)
            try #require(panel.canResumeCopies && auto.phase == .off)
            panel.resumeCopies()
            try #require(panel.transfer == nil && auto.phase == .checking && auto.receipt == nil)
            await auto.check()
            try #require(auto.phase == .active && auto.receipt == receipt && auto.recordState == .off)
            await auto.check()
            #expect(try files(copies).count == 1)
            #expect(try files(keys).count == 1)
            try addUnit(in: next)
            await auto.check()
            #expect(auto.receipt?.checkpoint != receipt.checkpoint)
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            auto.stop()
        }
    }

    @Test
    func changesAfterReviewNeverTurnReopeningIntoANewBackupEvenOnRetry() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            auto.stop()
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            try #require(panel.canResumeCopies)
            try addUnit(in: session)
            panel.resumeCopies()
            await auto.check()
            #expect(auto.phase == .failed && auto.pauseReason == .resume && auto.receipt == nil)
            auto.retry()
            await auto.check()
            #expect(auto.phase == .failed && auto.receipt == nil)
            #expect(try files(copies).count == 1)
            #expect(try files(keys).count == 1)
            auto.stop()
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            #expect(panel.resumeMismatch && !panel.canResumeCopies)
            panel.resumeCopies()
            #expect(panel.transfer?.review?.matchedProof == true && auto.phase == .off)
        }
    }

    private func reviewFolders(
        _ panel: CounterBackupViewModel,
        proof: URL,
        keys: URL,
        copies: URL
    ) async throws {
        panel.startCheckedLookup()
        let transfer = try #require(panel.transfer)
        await select(proof, in: transfer)
        transfer.switchKeyMode()
        await select(keys, in: transfer)
        await select(copies, in: transfer)
        try #require(transfer.review?.matchedProof == true)
    }

    @Test(arguments: ["copies", "keys", "record", "credential", "archive", "session"])
    func reopeningRechecksAllGrantsBeforeAllowingFutureWrites(change: String) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            auto.stop()
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            try #require(panel.canResumeCopies)
            let manager = FileManager.default
            switch change {
            case "copies", "keys":
                let folder = change == "copies" ? copies : keys
                let other = folder.deletingLastPathComponent().appending(component: "previous")
                try manager.moveItem(at: folder, to: other)
                try manager.copyItem(at: other, to: folder)
            case "record":
                try manager.removeItem(at: record)
            case "session":
                await session.signOut()
            default:
                let file = try #require(files(change == "credential" ? keys : copies).first)
                try (Data(contentsOf: file) + Data([32])).write(to: file)
            }
            panel.resumeCopies()
            await auto.check()
            #expect(auto.phase == (change == "session" ? .denied : .failed))
            auto.retry()
            await auto.check()
            #expect(auto.phase == (change == "session" ? .denied : .failed))
            #expect(auto.receipt == nil)
            #expect(try files(copies).count == 1)
            #expect(try files(keys).count == 1)
        }
    }

    @Test
    func aReviewCannotReplaceAnActiveCycleOrReuseIndividualFileGrants() async throws {
        try await withFolders { _, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            let request = try #require(auto.requestID)
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            #expect(!panel.canResumeCopies && !panel.canOpenInventory)
            panel.openInventory()
            panel.resumeCopies()
            #expect(auto.requestID == request && panel.transfer?.review != nil && panel.inventory == nil)
            panel.endTransfer()
            auto.stop()
            for byFile in [true, false] {
                panel.startCheckedLookup()
                let transfer = try #require(panel.transfer)
                await select(record, in: transfer)
                if byFile {
                    let key = try #require(files(keys).first)
                    await select(key, in: transfer)
                    await select(copies, in: transfer)
                } else {
                    transfer.switchKeyMode()
                    await select(keys, in: transfer)
                    transfer.switchLookupMode()
                    let copy = try #require(files(copies).first)
                    await select(copy, in: transfer)
                }
                #expect(transfer.review?.matchedProof == true && !panel.canResumeCopies)
                #expect(!panel.canOpenInventory)
                panel.openInventory()
                #expect(panel.inventory == nil)
                panel.resumeCopies()
                #expect(auto.phase == .off)
                panel.endTransfer()
            }
        }
    }

    @Test
    func identicalBalancesDoNotHideDifferentMovementsAfterReopening() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            auto.stop()
            try addUnit(in: session)
            let adjustment = try PrepareStockAdjustmentUseCase()(
                id: StockMovementID(rawValue: viewModelUUID(2222)),
                productID: DevelopDemoProductScenario.primaryProductID,
                quantityDelta: -1,
                reason: "Synthetic correction",
                occurredAt: Date(timeIntervalSince1970: 1_790_641_100)
            )
            let context = ModelContext(session.composition.modelContainer)
            let stock = StockLocalDataSource()
            _ = try stock.append(adjustment, in: context)
            try #require(stock.quantity(for: DevelopDemoProductScenario.primaryProductID, in: context) == 8)
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            #expect(panel.transfer?.review?.report.stock.map(\.units).sorted() == [2, 8])
            #expect(panel.resumeMismatch && !panel.canResumeCopies)
            panel.resumeCopies()
            #expect(auto.phase == .off)
            #expect(try files(copies).count == 1)
        }
    }

    @Test(arguments: ["failed", "waiting", "active"])
    func aNewerReviewCancelsOnlyAnUnconfirmedResumption(state: String) async throws {
        try await withFolders { session, _, copies, keys in
            let root = copies.deletingLastPathComponent()
            let pending = root.appending(component: "pending")
            let service = try practiceService(session) { _ in
                if FileManager.default.fileExists(atPath: pending.path()) {
                    return CounterDownloadSignals(ubiquitous: true, conflict: false, downloading: true)
                }
                return CounterDownloadSignals()
            }
            let auto = CounterAutomaticBackupViewModel(make: service.automaticCheck)
            let panel = CounterBackupViewModel(
                create: service.capture,
                importCopy: service.importCopy,
                checkedLookup: service.checkedLookup,
                automatic: auto
            )
            configure(auto, copies, keys)
            await auto.check()
            let receipt = try #require(auto.receipt)
            let older = try await exportProof(panel, beside: copies)
            auto.stop()
            configure(auto, copies, keys)
            await auto.check()
            let later = try #require(auto.receipt)
            try #require(later.date > receipt.date)
            auto.stop()
            try await reviewFolders(panel, proof: older, keys: keys, copies: copies)
            panel.resumeCopies()
            let manager = FileManager.default
            let moved = root.appending(component: "held")
            if state == "failed" {
                try manager.moveItem(at: older, to: moved)
            } else if state == "waiting" {
                try Data().write(to: pending)
            }
            await auto.check()
            if state == "failed" {
                try #require(auto.phase == .failed)
            } else if state == "waiting" {
                try #require(auto.phase == .waiting)
                try manager.removeItem(at: pending)
            } else {
                try #require(auto.phase == .active)
            }

            panel.startImport()
            let transfer = try #require(panel.transfer)
            let copy = try #require(files(copies).first { $0.lastPathComponent.hasPrefix(later.reference) })
            let key = try #require(files(keys).first { $0.lastPathComponent.hasPrefix(later.reference) })
            await select(copy, in: transfer)
            await select(key, in: transfer)
            try #require(transfer.review?.date == later.date)
            #expect(panel.stoppedEarlierResume == (state != "active"))
            #expect(auto.phase == (state == "active" ? .active : .off))
            panel.endTransfer()
            #expect(!panel.stoppedEarlierResume)
            if state == "failed" {
                try manager.moveItem(at: moved, to: older)
            }
            auto.retry()
            await auto.check()
            #expect(auto.phase == (state == "active" ? .active : .off))
            #expect(auto.receipt == (state == "active" ? receipt : nil))
            #expect(try files(copies).count == 2)
            auto.stop()
        }
    }

    @Test
    func cleanCounterUsesOnlyRecoveredStockAndExportsItsNextCheckpoint() async throws {
        try await withFolders { first, source, copies, keys in
            try addUnit(in: first)
            let original = try #require(source.automatic)
            configure(original, copies, keys)
            await original.check()
            let record = try await exportProof(source, beside: copies)
            original.stop()
            await first.signOut()
            let clean = try await DemoTestSession.make(configuration: .counter)
            defer { clean.observation.cancel() }
            let panel = try #require(clean.composition.dependencies.makeCounterBackup?())
            let local = try #require(panel.automatic)
            let before = try CounterBackupSnapshot.read(from: clean.composition.modelContainer, principal: "qa")
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            try #require(panel.resumeMismatch && panel.canOpenInventory)
            let reviewed = try #require(panel.transfer?.review?.report)
            panel.openInventory()
            let work = try #require(panel.inventory)
            let id = DevelopDemoProductScenario.primaryProductID
            work.select(id)
            #expect(work.selected == nil && local.phase == .checking)
            await local.check()
            try #require(work.state == .ready && work.report == reviewed)
            #expect(try files(copies).count == 1)
            work.select(id)
            #expect(work.selected?.units == 9 && work.remaining == 8)
            work.cancelSelection()
            #expect(work.remaining == nil && !work.canConfirm)
            work.confirm()
            #expect(work.report == reviewed)
            work.select(id)
            work.confirm()
            work.confirm()
            #expect(work.state == .pending && local.phase == .checking && work.changePending)
            panel.startCheckedLookup()
            panel.startProofExport()
            panel.requestCreation()
            #expect(panel.transfer == nil && !panel.isBusy)
            #expect(work.report.stock.map(\.units).sorted() == [2, 8])
            #expect(work.report.movements == reviewed.movements + 1)
            #expect(work.report.billing == reviewed.billing)
            await local.check()
            await local.check()
            try #require(work.state == .saved)
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            let folder = record.deletingLastPathComponent()
            panel.startProofExport()
            let export = try #require(panel.transfer)
            await select(folder, in: export)
            try #require(export.step == .proofSaved)
            panel.endTransfer()
            let latest = try #require(files(folder).first { $0.lastPathComponent != record.lastPathComponent })
            panel.discardInventory()
            #expect(panel.inventory == nil && local.phase == .off)
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            #expect(panel.isEarlierReview && !panel.canOpenInventory)
            panel.endTransfer()
            #expect(try CounterBackupSnapshot.read(from: clean.composition.modelContainer, principal: "qa") == before)
            let third = try await DemoTestSession.make(configuration: .counter)
            defer { third.observation.cancel() }
            let next = try #require(third.composition.dependencies.makeCounterBackup?())
            try await reviewFolders(next, proof: latest, keys: keys, copies: copies)
            #expect(next.transfer?.review?.report == work.report)
            next.openInventory()
            await next.automatic?.check()
            #expect(next.inventory?.state == .ready)
            next.discardInventory()
        }
    }

    @Test(arguments: ["proof", "session", "cancel", "retry"])
    func recoveredInventoryRequiresValidGrantsForEveryStage(change: String) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            auto.stop()
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            panel.openInventory()
            let work = try #require(panel.inventory)
            if change == "proof" {
                try FileManager.default.removeItem(at: record)
            }
            await auto.check()
            let id = DevelopDemoProductScenario.primaryProductID
            let original = work.report
            work.select(id)
            if change == "session" {
                await session.signOut()
            } else if change == "cancel" {
                panel.discardInventory()
            } else if change == "retry" {
                let key = try #require(files(keys).first)
                let bytes = try Data(contentsOf: key)
                try FileManager.default.removeItem(at: key)
                work.confirm()
                await auto.check()
                #expect(work.state == .paused && auto.proofExport == nil)
                work.select(id)
                work.confirm()
                try bytes.write(to: key)
                auto.retry()
                await auto.check()
                #expect(work.state == .saved && work.report.movements == original.movements + 1)
                #expect(try files(copies).count == 2)
                panel.discardInventory()
                return
            }
            work.confirm()
            await auto.check()
            #expect(work.report == original)
            #expect(try files(copies).count == 1)
            if change == "proof" {
                #expect(work.state == .paused && auto.receipt == nil)
            } else if change == "session" {
                #expect(work.state == .denied)
            }
            panel.discardInventory()
        }
    }

    @Test
    func recoveredEntryRequiresPositiveWholeUnitsAndAnExactBalance() throws {
        typealias Balance = CounterBackupReport.Balance
        let id = DevelopDemoProductScenario.primaryProductID
        let zero = Balance(id: id, name: "Gel", units: 0)
        let negative = Balance(id: id, name: "Gel", units: -3)
        let other = Balance(id: ProductID(rawValue: viewModelUUID(555)), name: " GEL ", units: 1)
        let full = Balance(id: id, name: "Gel", units: Int.max)
        #expect(zero.receiving(" 003 ") == 3)
        #expect(negative.receiving("2") == -1)
        #expect(zero.receiving(String(Int.max)) == Int.max)
        #expect(full.receiving("1") == nil)
        #expect(zero.matches(in: [zero]))
        #expect(!zero.matches(in: [negative]))
        #expect(!zero.matches(in: [zero, other]))
        for input in ["", "  ", "0", "-1", "+1", "3,5", "2.0", "1e2", "1 000", String(UInt.max)] {
            #expect(zero.receiving(input) == nil)
        }
    }

    @Test
    func recoveredEntryCreatesOneAutomaticRecordAndReopensInAFreshSession() async throws {
        try await withFolders { source, original, copies, keys in
            try addUnit(in: source)
            let initial = try #require(original.automatic)
            configure(initial, copies, keys)
            await initial.check()
            let proof = try await exportProof(original, beside: copies)
            initial.stop()
            await source.signOut()

            let clean = try await DemoTestSession.make(configuration: .counter)
            defer { clean.observation.cancel() }
            let panel = try #require(clean.composition.dependencies.makeCounterBackup?())
            let auto = try #require(panel.automatic)
            let local = try CounterBackupSnapshot.read(from: clean.composition.modelContainer, principal: "qa")
            try await reviewFolders(panel, proof: proof, keys: keys, copies: copies)
            try #require(panel.resumeMismatch)
            panel.openInventory()
            let work = try #require(panel.inventory)
            let id = DevelopDemoProductScenario.primaryProductID
            let before = work.report
            work.beginEntry(id)
            #expect(work.selected == nil)
            await auto.check()
            let records = try recordFolder(beside: copies)
            auto.chooseRecords()
            auto.selected(.success([records]))
            await auto.check()
            let first = try #require(files(records).first)
            work.beginEntry(id)
            work.entryText = "0"
            work.reviewEntry()
            work.confirm()
            #expect(work.state == .entering && work.entryError != nil)
            work.entryText = "2"
            await auto.check()
            #expect(work.entryText == "2" && work.entryError == nil)
            work.reviewEntry()
            #expect(work.state == .reviewing && work.remaining == 11)
            work.editEntry()
            work.confirm()
            #expect(work.state == .entering && work.entryText == "2")
            work.cancelSelection()
            work.confirm()
            #expect(work.report == before && work.entryText.isEmpty)
            work.beginEntry(id)
            work.entryText = "3"
            work.reviewEntry()
            try #require(work.entryUnits == 3 && work.remaining == 12)
            work.confirm()
            work.confirm()
            work.beginEntry(id)
            #expect(work.state == .pending && work.selected == nil)
            await auto.check()
            await auto.check()
            #expect(work.state == .saved && auto.recordState == .verified)
            #expect(work.report.stock.map(\.units).sorted() == [2, 12])
            #expect(work.report.movements == before.movements + 1)
            #expect(work.report.billing == before.billing && work.report.sales == before.sales)
            #expect(try files(copies).count == 2)
            #expect(try files(keys).count == 2)
            #expect(try files(records).count == 2)
            let latest = try #require(files(records).first { $0 != first })
            panel.discardInventory()
            #expect(try CounterBackupSnapshot.read(from: clean.composition.modelContainer, principal: "qa") == local)

            let third = try await DemoTestSession.make(configuration: .counter)
            defer { third.observation.cancel() }
            let next = try #require(third.composition.dependencies.makeCounterBackup?())
            try await reviewFolders(next, proof: latest, keys: keys, copies: copies)
            next.openInventory()
            await next.automatic?.check()
            #expect(next.inventory?.state == .ready)
            #expect(next.inventory?.report == work.report)
            next.discardInventory()
        }
    }

    @Test(arguments: ["revoked", "retry", "rescue", "discard"])
    func recoveredEntryCannotBeRepeatedAfterAnInterruption(_ interruption: String) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            auto.stop()
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            panel.openInventory()
            await auto.check()
            let work = try #require(panel.inventory)
            let id = DevelopDemoProductScenario.primaryProductID
            let before = work.report
            work.beginEntry(id)
            work.entryText = "1"
            work.reviewEntry()
            work.entryText = "4"
            work.confirm()
            #expect(work.report == before && work.state == .entering)
            work.reviewEntry()
            try #require(work.canConfirmEntry)
            if interruption == "revoked" || interruption == "discard" {
                if interruption == "revoked" {
                    await session.signOut()
                } else {
                    panel.discardInventory()
                }
                work.confirm()
                await auto.check()
                #expect(work.state == .denied && work.report == before)
                #expect(try files(copies).count == 1)
                return
            }
            let key = try #require(files(keys).first)
            let bytes = try Data(contentsOf: key)
            try FileManager.default.removeItem(at: key)
            work.confirm()
            await auto.check()
            try #require(work.canRescue && work.state == .paused)
            work.beginEntry(id)
            work.confirm()
            if interruption == "retry" {
                try bytes.write(to: key)
                auto.retry()
            } else {
                let fresh = try newFolders(beside: copies, prefix: "delivery")
                work.beginRescue()
                try await selectRescue(fresh, in: auto)
                auto.confirmRescue()
            }
            await auto.check()
            work.confirm()
            #expect(work.state == .saved && !work.changePending)
            #expect(work.report.stock.map(\.units).sorted() == [2, 12])
            #expect(work.report.movements == before.movements + 1)
            if interruption == "rescue" {
                #expect(auto.recordState == .verified)
            }
            panel.discardInventory()
        }
    }

    @Test
    func rejectedDeliveryKeepsTheDraftButRequiresAnotherReview() async throws {
        try await withFolders { _, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            auto.stop()
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            let review = try #require(panel.transfer?.review)
            let isolated = try #require(review.practice)
            var attempts = 0
            let practice = CounterInventoryPractice(
                resume: isolated.resume,
                adjust: { item, delta, reason in
                    attempts += 1
                    if attempts == 2 { throw CounterBackupFailure.invalid }
                    try isolated.adjust(item, delta, reason)
                }
            )
            let work = CounterInventoryPracticeViewModel(review: review, practice: practice, automatic: auto)
            defer { work.invalidate() }
            await auto.check()
            let id = DevelopDemoProductScenario.primaryProductID
            work.select(id)
            work.confirm()
            await auto.check()
            try #require(work.state == .saved)
            let before = work.report
            work.beginEntry(id)
            work.entryText = "003"
            work.reviewEntry()
            work.confirm()
            work.confirm()
            #expect(attempts == 2 && work.report == before && !work.changePending)
            #expect(work.state == .rejected && !work.canSelect && !work.canConfirmEntry)
            #expect(work.selected?.id == id && work.entryText == "003" && work.entryUnits == nil)
            work.reviewEntry()
            #expect(work.state == .reviewing && work.remaining == 10)
            work.confirm()
            await auto.check()
            #expect(attempts == 3 && work.state == .saved && work.entryText.isEmpty)
            #expect(work.report.stock.map(\.units).sorted() == [2, 10])
            #expect(try files(copies).count == 3)
        }
    }

    @Test
    func recoveredConsumptionRequiresOneAvailableUnambiguousProduct() {
        let id = DevelopDemoProductScenario.primaryProductID
        let first = CounterBackupReport.Balance(id: id, name: "Gel", units: 1)
        let other = CounterBackupReport.Balance(id: ProductID(rawValue: viewModelUUID(555)), name: " GEL ", units: 3)
        let third = CounterBackupReport.Balance(id: ProductID(rawValue: viewModelUUID(556)), name: "Gel A", units: 1)
        let ambiguous = CounterBackupReport.Balance.ambiguousIDs(in: [first, other, third])
        #expect(ambiguous == Set([first.id, other.id]))
        #expect(first.canFinish(in: [first]))
        #expect(!first.canFinish(in: [first, other]))
        for units in [0, -1] {
            let empty = CounterBackupReport.Balance(id: id, name: "Gel", units: units)
            #expect(!empty.canFinish(in: [empty]))
        }
    }

    @Test
    func movePendingInventoryToNewFoldersAndRecoverWithoutRepeatingConsumption() async throws {
        try await withInterruptedPractice { session, panel, copies, keys, fresh in
            let auto = try #require(panel.automatic)
            let work = try #require(panel.inventory)
            let before = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let adjusted = work.report
            try #require(work.canRescue && work.changePending)
            let old = try #require(auto.receipt?.checkpoint)
            work.beginRescue()
            try await selectRescue(fresh, in: auto)
            #expect(auto.rescue?.step == .ready)
            for url in fresh {
                #expect(try files(url).isEmpty)
            }
            auto.confirmRescue()
            auto.confirmRescue()
            try #require(auto.phase == .checking && work.changePending && auto.recordState == .pending)
            await auto.check()
            try #require(work.state == .saved && auto.recordState == .verified && !work.changePending)
            #expect(auto.receipt?.checkpoint != old && !work.canRescue)
            await auto.check()
            for url in fresh {
                #expect(try files(url).count == 1)
            }
            let proof = try #require(files(fresh[2]).first)
            work.select(DevelopDemoProductScenario.primaryProductID)
            work.confirm()
            await auto.check()
            try #require(auto.recordState == .verified && work.state == .saved)
            for url in fresh {
                #expect(try files(url).count == 2)
            }
            let latest = try #require(files(fresh[2]).first { $0 != proof })
            let final = work.report
            #expect(final.movements == adjusted.movements + 1)
            panel.discardInventory()
            #expect(try files(copies).count == 1)
            #expect(try files(keys).isEmpty)
            #expect(try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa") == before)
            let clean = try await DemoTestSession.make(configuration: .counter)
            defer { clean.observation.cancel() }
            let next = try #require(clean.composition.dependencies.makeCounterBackup?())
            try await reviewFolders(next, proof: proof, keys: fresh[1], copies: fresh[0])
            #expect(next.transfer?.review?.report == adjusted)
            next.endTransfer()
            try await reviewFolders(next, proof: latest, keys: fresh[1], copies: fresh[0])
            #expect(next.transfer?.review?.report == final)
            next.openInventory()
            await next.automatic?.check()
            #expect(next.inventory?.state == .ready)
            next.discardInventory()
        }
    }

    @Test(arguments: [0, 1, 2])
    func rescueRejectsReplacedFolderAndRemainsAvailable(index: Int) async throws {
        try await withInterruptedPractice { _, panel, copies, _, fresh in
            let auto = try #require(panel.automatic)
            let work = try #require(panel.inventory)
            let adjusted = work.report
            work.beginRescue()
            try await selectRescue(fresh, in: auto)
            let moved = fresh[index].deletingLastPathComponent().appending(component: "replaced")
            try FileManager.default.moveItem(at: fresh[index], to: moved)
            try FileManager.default.createDirectory(at: fresh[index], withIntermediateDirectories: false)
            auto.confirmRescue()
            await auto.check()
            #expect(work.state == .paused && work.canRescue && work.changePending)
            for url in fresh + [moved] {
                #expect(try files(url).isEmpty)
            }
            work.beginRescue()
            try await selectRescue([copies], in: auto)
            #expect(auto.rescue?.failure == .overlap)
            let final = try newFolders(beside: copies, prefix: "last")
            try await selectRescue(final, in: auto)
            auto.confirmRescue()
            await auto.check()
            #expect(work.state == .saved && work.report == adjusted && auto.recordState == .verified)
            panel.discardInventory()
        }
    }

    @Test(arguments: ["cancel", "denied", "discard"])
    func rescueRequiresDistinctDestinationsAndLiveConsent(change: String) async throws {
        try await withInterruptedPractice { session, panel, copies, keys, fresh in
            let auto = try #require(panel.automatic)
            let work = try #require(panel.inventory)
            let receipt = auto.receipt
            work.beginRescue()
            try await selectRescue([keys, fresh[0], copies], in: auto)
            #expect(auto.rescue?.step == .keys && auto.rescue?.failure == .overlap)
            try await selectRescue([fresh[0], fresh[1], fresh[0]], in: auto)
            #expect(auto.rescue?.step == .records && auto.rescue?.failure == .overlap)
            try await selectRescue([fresh[2]], in: auto)
            try #require(auto.rescue?.step == .ready)
            auto.retry()
            #expect(auto.phase == .failed)
            switch change {
            case "denied": await session.signOut()
            case "discard": panel.discardInventory()
            default: auto.cancelRescue()
            }
            auto.confirmRescue()
            await auto.check()
            if change == "cancel" {
                #expect(work.canRescue && work.changePending && auto.receipt == receipt && auto.phase == .failed)
            } else {
                #expect(work.state == .denied)
            }
            for url in fresh {
                #expect(try files(url).isEmpty)
            }
            panel.discardInventory()
        }
    }

    private func selectRescue(_ folders: [URL], in auto: CounterAutomaticBackupViewModel) async throws {
        for folder in folders {
            let rescue = try #require(auto.rescue)
            rescue.choose()
            rescue.selected(.success([folder]))
            await auto.performRescueSelection()
        }
    }

    private func newFolders(beside copies: URL, prefix: String) throws -> [URL] {
        try (0...2).map { index in
            let folder = copies.deletingLastPathComponent()
                .appending(component: "\(prefix)-\(index)", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
            return folder
        }
    }

    private func withInterruptedPractice(
        _ run: @MainActor (DemoTestSession, CounterBackupViewModel, URL, URL, [URL]) async throws -> Void
    ) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let record = try await exportProof(panel, beside: copies)
            auto.stop()
            try await reviewFolders(panel, proof: record, keys: keys, copies: copies)
            panel.openInventory()
            let work = try #require(panel.inventory)
            #expect(!work.canRescue)
            await auto.check()
            let key = try #require(files(keys).first)
            try FileManager.default.removeItem(at: key)
            work.select(DevelopDemoProductScenario.primaryProductID)
            work.confirm()
            await auto.check()
            try #require(work.state == .paused)
            try await run(session, panel, copies, keys, newFolders(beside: copies, prefix: "rescue"))
        }
    }

    @Test
    func losingTheNewRecordFolderPreservesTheVerifiedPairAndCanBeRepairedAlone() async throws {
        try await withInterruptedPractice { _, panel, copies, _, fresh in
            let auto = try #require(panel.automatic)
            let work = try #require(panel.inventory)
            work.beginRescue()
            try await selectRescue(fresh, in: auto)
            auto.confirmRescue()
            await auto.check()
            try #require(work.state == .saved && auto.recordState == .verified)
            let checkpoint = auto.receipt?.checkpoint
            let moved = copies.deletingLastPathComponent().appending(component: "previous-records")
            try FileManager.default.moveItem(at: fresh[2], to: moved)
            try FileManager.default.createDirectory(at: fresh[2], withIntermediateDirectories: false)
            await auto.check()
            try #require(auto.recordAttention && work.state == .saved && !work.canRescue)
            #expect(try files(fresh[2]).isEmpty)
            auto.chooseRecords()
            auto.selected(.success([fresh[2]]))
            await auto.check()
            #expect(auto.recordState == .verified && auto.receipt?.checkpoint == checkpoint)
            for url in fresh {
                #expect(try files(url).count == 1)
            }
            panel.discardInventory()
        }
    }

    @Test
    func cancelRescueIgnoresLatePickerAndAllowsTheOriginalRouteToRetry() async throws {
        try await withInterruptedPractice { _, panel, _, _, fresh in
            let auto = try #require(panel.automatic)
            let work = try #require(panel.inventory)
            work.beginRescue()
            let rescue = try #require(auto.rescue)
            rescue.choose()
            rescue.cancelPicker()
            rescue.selected(.success([fresh[0]]))
            #expect(rescue.requestID == nil && rescue.step == .copies)
            rescue.choose()
            rescue.selected(.success([]))
            let first = try #require(rescue.failureID)
            rescue.choose()
            rescue.selected(.success([]))
            #expect(rescue.failure == .unavailable && rescue.failureID != nil && rescue.failureID != first)
            rescue.choose()
            rescue.selected(.success([fresh[0]]))
            try #require(rescue.requestID != nil)
            auto.cancelRescue()
            try await rescue.perform()
            auto.retry()
            #expect(auto.phase == .checking && auto.rescue == nil)
            await auto.check()
            #expect(work.changePending && work.canRescue)
            panel.discardInventory()
        }
    }

    @Test
    func rescueRejectsDescendantsOfRenamedBackupFolders() async throws {
        try await withInterruptedPractice { _, panel, copies, _, fresh in
            let auto = try #require(panel.automatic)
            let work = try #require(panel.inventory)
            let archive = copies.deletingLastPathComponent().appending(component: "renamed")
            try FileManager.default.moveItem(at: copies, to: archive)
            let nested = archive.appending(path: "nested/keys", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
            work.beginRescue()
            try await selectRescue([fresh[0], nested], in: auto)
            #expect(auto.rescue?.failure == .overlap)
            #expect(auto.rescue?.step == .keys && work.changePending)
            #expect(try files(nested).isEmpty)
            try await selectRescue([fresh[1], fresh[2]], in: auto)
            auto.confirmRescue()
            await auto.check()
            #expect(work.state == .saved && auto.recordState == .verified)
            #expect(try files(nested).isEmpty)
            panel.discardInventory()
        }
    }

    private func startReference(_ panel: CounterBackupViewModel, code: String) throws -> CounterTransferViewModel {
        panel.startCheckedLookup()
        let transfer = try #require(panel.transfer)
        transfer.enterReference()
        transfer.codeText = code
        transfer.submitReference()
        try #require(transfer.step == .referenceKey && transfer.selectsFolder)
        return transfer
    }

    private func enableRecords(_ auto: CounterAutomaticBackupViewModel, beside copies: URL) async throws -> URL {
        let records = try recordFolder(beside: copies)
        auto.chooseRecords()
        auto.selected(.success([records]))
        await auto.check()
        try #require(auto.recordState == .verified)
        return records
    }

    @Test
    func referenceSelectsOneVersionAndResumesThreeFoldersFromACleanInstallation() async throws {
        try await withFolders { session, original, copies, keys in
            let previous = try #require(original.automatic)
            configure(previous, copies, keys)
            await previous.check()
            let records = try await enableRecords(previous, beside: copies)
            try addUnit(in: session)
            await previous.check()
            let code = try #require(previous.receipt?.reference)
            previous.stop()
            await session.signOut()

            let clean = try await DemoTestSession.make(configuration: .counter)
            defer { clean.observation.cancel() }
            let panel = try #require(clean.composition.dependencies.makeCounterBackup?())
            let auto = try #require(panel.automatic)
            let transfer = try startReference(panel, code: " \(code.lowercased())\n")
            await select(keys, in: transfer)
            try #require(transfer.step == .referenceRecord && transfer.reference == code)
            await select(records, in: transfer)
            transfer.switchLookupMode()
            try #require(transfer.step == .copyFolder && transfer.selectsFolder)
            await select(copies, in: transfer)
            try #require(transfer.review?.resumesRecords == true && panel.resumeMismatch)
            #expect(auto.phase == .off)
            panel.openInventory()
            await auto.check()
            let work = try #require(panel.inventory)
            try #require(auto.recordState == .verified && work.state == .ready)
            #expect(work.report.stock.map(\.units).sorted() == [2, 9])
            #expect(try files(records).count == 2)
            work.select(DevelopDemoProductScenario.primaryProductID)
            work.confirm()
            await auto.check()
            await auto.check()
            #expect(work.state == .saved && auto.recordState == .verified)
            for folder in [copies, keys, records] {
                #expect(try files(folder).count == 3)
            }
            let nextCode = try #require(auto.receipt?.reference)
            #expect(nextCode != code)
            panel.discardInventory()
            let next = try startReference(panel, code: nextCode)
            for folder in [keys, records, copies] {
                await select(folder, in: next)
            }
            #expect(next.review?.report == work.report)
        }
    }

    @Test(arguments: ["missing", "replaced", "success"])
    func firstReferenceCheckNeverRepairsOrRecreatesARecord(_ scenario: String) async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let records = try await enableRecords(auto, beside: copies)
            let code = try #require(auto.receipt?.reference)
            auto.stop()
            let transfer = try startReference(panel, code: code)
            for folder in [keys, records, copies] {
                await select(folder, in: transfer)
            }
            try #require(panel.canResumeCopies)
            panel.resumeCopies()
            let file = try #require(files(records).first)
            if scenario == "missing" {
                try FileManager.default.removeItem(at: file)
            } else if scenario == "replaced" {
                let old = records.deletingLastPathComponent().appending(component: "old")
                try FileManager.default.moveItem(at: records, to: old)
                try FileManager.default.copyItem(at: old, to: records)
            }
            await auto.check()
            try addUnit(in: session)
            if scenario == "success" {
                try #require(auto.phase == .active && auto.recordState == .verified)
                await auto.check()
                #expect(try files(records).count == 2)
            } else {
                try #require(auto.phase == .failed && auto.receipt == nil)
                auto.retry()
                await auto.check()
                #expect(auto.phase == .failed && auto.receipt == nil)
                #expect(try files(records).count == (scenario == "missing" ? 0 : 1))
                #expect(try files(copies).count == 1)
                #expect(try files(keys).count == 1)
            }
        }
    }

    @Test
    func referenceRequiresEightASCIIHexDigitsAndCancellationReleasesTheSelection() async throws {
        try await withFolders { _, panel, _, _ in
            panel.startCheckedLookup()
            let transfer = try #require(panel.transfer)
            transfer.choose()
            transfer.enterReference()
            #expect(transfer.step == .openProof)
            transfer.cancelPicker()
            transfer.enterReference()
            let examples = ["", "12AB345", "123456789", "1234 678", "1234567Ｇ", "１２３４５６７８", "../ABCDE", "1234567g"]
            for invalid in examples {
                transfer.codeText = invalid
                transfer.submitReference()
                transfer.choose()
                #expect(transfer.step == .referenceEntry && transfer.failure == .unavailable)
                #expect(!transfer.showsPicker)
                let firstError = try #require(transfer.failureID)
                transfer.submitReference()
                #expect(transfer.failureID != nil && transfer.failureID != firstError)
            }
            transfer.codeText = " a1b2c3d4 "
            transfer.submitReference()
            #expect(transfer.reference == "A1B2C3D4" && transfer.codeText.isEmpty && transfer.failure == nil)
            transfer.choose()
            transfer.cancelPicker()
            #expect(transfer.step == .referenceKey)
            panel.endTransfer()
            transfer.selected(.success([FileManager.default.temporaryDirectory]))
            #expect(transfer.step == .denied && transfer.requestID == nil && transfer.reference == nil)
        }
    }

    @Test
    func referenceChecksEachFolderBeforeReadingAndRejectsRenamedFiles() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let records = try await enableRecords(auto, beside: copies)
            let code = try #require(auto.receipt?.reference)
            let original = try #require(files(keys).first)
            let proof = try #require(files(records).first)
            try addUnit(in: session)
            await auto.check()
            auto.stop()
            let other = try #require(files(keys).first { $0 != original })
            let otherProof = try #require(files(records).first { $0 != proof })
            let transfer = try startReference(panel, code: code)
            let keyBytes = try Data(contentsOf: original)
            try Data(contentsOf: other).write(to: original)
            await select(keys, in: transfer)
            #expect(transfer.failure == .proofMismatch && transfer.step == .referenceKey)
            try keyBytes.write(to: original)
            await select(keys, in: transfer)
            await select(keys, in: transfer)
            #expect(transfer.failure == .sameFolder && transfer.step == .referenceRecord)
            let recordBytes = try Data(contentsOf: proof)
            try FileManager.default.removeItem(at: proof)
            await select(records, in: transfer)
            #expect(transfer.failure == .unavailable && transfer.step == .referenceRecord)
            try Data(contentsOf: otherProof).write(to: proof)
            await select(records, in: transfer)
            #expect(transfer.failure == .proofMismatch && transfer.step == .referenceRecord)
            try recordBytes.write(to: proof)
            await select(records, in: transfer)
            for folder in [keys, records, records.deletingLastPathComponent()] {
                await select(folder, in: transfer)
                #expect(transfer.failure == .sameFolder && transfer.step == .copyFolder)
            }
            await session.signOut()
            await select(copies, in: transfer)
            #expect(transfer.step == .denied && transfer.review == nil && !transfer.usesReference)
        }
    }

    @Test
    func conflictingRecordDoesNotFallBackToAnotherVersionOrAllowAnUnverifiedReview() async throws {
        try await withFolders { session, panel, copies, keys in
            let auto = try #require(panel.automatic)
            configure(auto, copies, keys)
            await auto.check()
            let records = try await enableRecords(auto, beside: copies)
            let code = try #require(auto.receipt?.reference)
            auto.stop()
            let marker = copies.deletingLastPathComponent().appending(component: "conflict")
            let service = try practiceService(session) { url in
                guard url.lastPathComponent.contains("-Check-"), FileManager.default.fileExists(atPath: marker.path())
                else { return CounterDownloadSignals() }
                return CounterDownloadSignals(ubiquitous: true, status: .current, conflict: true)
            }
            let model = CounterBackupViewModel(create: service.capture, checkedLookup: service.checkedLookup)
            let transfer = try startReference(model, code: code)
            await select(keys, in: transfer)
            try Data([1]).write(to: marker)
            await select(records, in: transfer)
            #expect(transfer.failure == .conflict && transfer.step == .referenceRecord)
            try FileManager.default.removeItem(at: marker)
            await select(records, in: transfer)
            try Data([1]).write(to: marker)
            await select(copies, in: transfer)
            #expect(transfer.failure == .conflict && transfer.step == .openProof && transfer.review == nil)
            #expect(transfer.canUseReference && transfer.reference == nil)
        }
    }

    private func openReferenceInventory(
        _ panel: CounterBackupViewModel,
        copies: URL,
        keys: URL
    ) async throws -> (CounterAutomaticBackupViewModel, CounterInventoryPracticeViewModel, URL) {
        let auto = try #require(panel.automatic)
        configure(auto, copies, keys)
        await auto.check()
        let records = try await enableRecords(auto, beside: copies)
        let code = try #require(auto.receipt?.reference)
        auto.stop()
        let transfer = try startReference(panel, code: code)
        for folder in [keys, records, copies] {
            await select(folder, in: transfer)
        }
        panel.openInventory()
        let work = try #require(panel.inventory)
        #expect(!work.canRelocate)
        await auto.check()
        try #require(work.state == .ready && work.canRelocate)
        return (auto, work, records)
    }

    @Test
    func relocatingBeforeAnAdjustmentCreatesAnIndependentRecoverableVersion() async throws {
        try await withFolders { session, panel, copies, keys in
            try addUnit(in: session)
            let (auto, work, records) = try await openReferenceInventory(panel, copies: copies, keys: keys)
            let original = try #require(auto.receipt)
            let report = work.report
            let fresh = try newFolders(beside: copies, prefix: "fresh")
            work.beginRelocation()
            try await selectRescue(fresh, in: auto)
            try #require(auto.rescue?.step == .ready && !work.canSelect && !auto.canCheckNow)
            await auto.check()
            for folder in fresh {
                #expect(try files(folder).isEmpty)
            }
            auto.confirmRescue()
            auto.confirmRescue()
            #expect(work.state == .opening && auto.relocation == .preparing)
            await auto.check()
            try #require(work.state == .ready && auto.recordState == .verified && auto.relocation == .copied)
            let moved = try #require(auto.receipt)
            #expect(moved.checkpoint != original.checkpoint && work.report == report)
            #expect(!work.canRelocate && work.lastChange == nil)
            for folder in [copies, keys, records] {
                #expect(try files(folder).count == 1)
                try FileManager.default.removeItem(at: folder)
            }
            await auto.check()
            #expect(auto.receipt == moved && auto.recordState == .verified)
            for folder in fresh {
                #expect(try files(folder).count == 1)
            }
            work.select(DevelopDemoProductScenario.primaryProductID)
            work.confirm()
            await auto.check()
            try #require(work.state == .saved && auto.recordState == .verified)
            let nextCode = try #require(auto.receipt?.reference)
            for folder in fresh {
                #expect(try files(folder).count == 2)
            }
            panel.discardInventory()
            for code in [moved.reference, nextCode] {
                let clean = try await DemoTestSession.make(configuration: .counter)
                defer { clean.observation.cancel() }
                let destination = try #require(clean.composition.dependencies.makeCounterBackup?())
                let transfer = try startReference(destination, code: code)
                for folder in [fresh[1], fresh[2], fresh[0]] {
                    await select(folder, in: transfer)
                }
                destination.openInventory()
                await destination.automatic?.check()
                #expect(destination.inventory?.state == .ready)
                #expect(destination.inventory?.report == (code == nextCode ? work.report : report))
                destination.discardInventory()
            }
        }
    }

    @Test(arguments: ["copies", "keys", "records", "destination", "revoked"])
    func relocationRechecksTheSourceAndDestinationsBeforeWriting(_ fault: String) async throws {
        try await withFolders { session, panel, copies, keys in
            let (auto, work, records) = try await openReferenceInventory(panel, copies: copies, keys: keys)
            let original = try #require(auto.receipt)
            let fresh = try newFolders(beside: copies, prefix: "move")
            work.beginRelocation()
            for old in [copies, keys, records, records.deletingLastPathComponent()] {
                try await selectRescue([old], in: auto)
                #expect(auto.rescue?.failure == .overlap)
            }
            try await selectRescue(fresh, in: auto)
            auto.confirmRescue()
            let folder: URL = switch fault {
            case "copies": copies
            case "keys": keys
            case "records": records
            default: fresh[2]
            }
            let moved = folder.deletingLastPathComponent().appending(component: "removed")
            if fault == "revoked" {
                await session.signOut()
            } else {
                try FileManager.default.moveItem(at: folder, to: moved)
                try FileManager.default.copyItem(at: moved, to: folder)
            }
            await auto.check()
            for url in fresh {
                #expect(try files(url).isEmpty)
            }
            #expect(!work.canSelect && work.lastChange == nil)
            if fault == "revoked" {
                #expect(auto.phase == .denied && auto.receipt == nil && !work.canRelocate)
                return
            }
            try #require(auto.phase == .failed && auto.receipt == original && work.canRelocate)
            try FileManager.default.removeItem(at: folder)
            try FileManager.default.moveItem(at: moved, to: folder)
            if fault == "destination" {
                work.beginRelocation()
                for old in [copies, keys, records] + fresh {
                    try await selectRescue([old], in: auto)
                    #expect(auto.rescue?.failure == .overlap)
                }
                let other = try newFolders(beside: copies, prefix: "alternate")
                try await selectRescue(other, in: auto)
                auto.confirmRescue()
            } else {
                auto.retry()
            }
            await auto.check()
            try #require(work.state == .ready && auto.relocation == .copied && auto.recordState == .verified)
            #expect(auto.receipt?.checkpoint != original.checkpoint)
            panel.discardInventory()
        }
    }

    @Test
    func cancellingRelocationPreservesMonitoringAndAnAdjustmentEndsEligibility() async throws {
        try await withFolders { _, panel, copies, keys in
            let (auto, work, records) = try await openReferenceInventory(panel, copies: copies, keys: keys)
            let id = DevelopDemoProductScenario.primaryProductID
            let monitor = try #require(auto.requestID)
            let fresh = try newFolders(beside: copies, prefix: "cancel")
            work.beginEntry(id)
            work.beginRelocation()
            #expect(auto.rescue == nil)
            work.cancelSelection()
            work.beginRelocation()
            let picker = try #require(auto.rescue)
            picker.choose()
            work.select(id)
            work.confirm()
            auto.checkNow()
            auto.stopRecords()
            #expect(work.selected == nil && auto.recordState == .verified && auto.requestID == monitor)
            auto.cancelRescue()
            picker.selected(.success([fresh[0]]))
            try await picker.perform()
            auto.confirmRescue()
            #expect(auto.rescue == nil && work.canRelocate && auto.requestID == monitor)
            work.select(id)
            work.confirm()
            await auto.check()
            work.beginRelocation()
            #expect(work.state == .saved && auto.rescue == nil && !work.canRelocate)
            #expect(try files(records).count == 2)
            #expect(try files(fresh[0]).isEmpty)
            panel.discardInventory()
        }
    }

    @Test(arguments: ["beforeKey", "readBack", "record"])
    func relocationDistinguishesPartialFilesFromFailedVerification(_ fault: String) async throws {
        try await withFolders { session, _, copies, keys in
            let fresh = try newFolders(beside: copies, prefix: "move")
            let suspended = keys.deletingLastPathComponent().appending(component: "suspended")
            let marker = keys.deletingLastPathComponent().appending(component: "failure")
            let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
            let service = CounterBackupService(
                principal: "qa",
                authorized: {
                    if fault == "beforeKey", FileManager.default.fileExists(atPath: marker.path()),
                       let written = try? self.files(fresh[0]), !written.isEmpty,
                       !FileManager.default.fileExists(atPath: suspended.path()) {
                        try? FileManager.default.moveItem(at: fresh[1], to: suspended)
                    }
                    return true
                },
                read: { snapshot },
                makeDestination: { try .inMemory(for: .franAlonso) },
                inspectDownload: { url in
                    let folder = url.deletingLastPathComponent().lastPathComponent
                    if fault != "beforeKey", folder == fresh[fault == "record" ? 2 : 0].lastPathComponent,
                       FileManager.default.fileExists(atPath: marker.path()) {
                        return CounterDownloadSignals(ubiquitous: true, status: .current, conflict: true)
                    }
                    return CounterDownloadSignals()
                }
            )
            let panel = CounterBackupViewModel(
                create: service.capture,
                checkedLookup: service.checkedLookup,
                automatic: CounterAutomaticBackupViewModel(make: service.automaticCheck)
            )
            let (auto, work, _) = try await openReferenceInventory(panel, copies: copies, keys: keys)
            let original = try #require(auto.receipt)
            work.beginRelocation()
            try await selectRescue(fresh, in: auto)
            auto.confirmRescue()
            try Data([1]).write(to: marker)
            await auto.check()
            try FileManager.default.removeItem(at: marker)
            #expect(try files(fresh[0]).count == 1)
            if fault == "record" {
                try #require(auto.phase == .active && auto.recordState == .conflict && auto.recordAttention)
                #expect(auto.receipt?.checkpoint != original.checkpoint && auto.relocation == .copied)
                auto.chooseRecords()
                auto.selected(.success([keys]))
                await auto.check()
                #expect(auto.recordState == .overlap)
                #expect(try files(keys).count == 1)
                auto.chooseRecords()
                auto.selected(.success([fresh[2]]))
            } else {
                try #require(work.state == .paused && auto.receipt == original && auto.relocation == .preparing)
                #expect(try files(fresh[2]).isEmpty)
                if fault == "beforeKey" {
                    try FileManager.default.moveItem(at: suspended, to: fresh[1])
                    #expect(try files(fresh[1]).isEmpty)
                }
                auto.retry()
            }
            await auto.check()
            await auto.check()
            #expect(auto.recordState == .verified && work.state == .ready && auto.relocation == .copied)
            #expect(try files(fresh[0]).count == (fault == "beforeKey" ? 2 : 1))
            #expect(try files(fresh[1]).count == 1)
            #expect(try files(fresh[2]).count == 1)
            panel.discardInventory()
        }
    }

    @Test
    func retiredFoldersStayExcludedFromAutomaticAndManualRecords() async throws {
        try await withFolders { _, panel, copies, keys in
            let (auto, work, records) = try await openReferenceInventory(panel, copies: copies, keys: keys)
            let fresh = try newFolders(beside: copies, prefix: "move")
            work.beginRelocation()
            try await selectRescue(fresh, in: auto)
            auto.confirmRescue()
            await auto.check()
            try #require(auto.recordState == .verified)
            auto.stopRecords()
            let nested = records.appending(component: "inside", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: false)
            for retired in [keys, copies, records, nested] {
                let before = Set(try files(retired))
                auto.chooseRecords()
                auto.selected(.success([retired]))
                await auto.check()
                #expect(auto.recordState == .overlap)
                #expect(Set(try files(retired)) == before)
                auto.stopRecords()
                panel.startProofExport()
                let transfer = try #require(panel.transfer)
                await select(retired, in: transfer)
                #expect(transfer.failure == .sameFolder)
                #expect(Set(try files(retired)) == before)
                panel.endTransfer()
            }
            auto.chooseRecords()
            auto.selected(.success([fresh[2]]))
            await auto.check()
            #expect(auto.recordState == .verified)
            #expect(try files(fresh[2]).count == 1)
            panel.discardInventory()
        }
    }

    private func practiceService(
        _ session: DemoTestSession,
        inspect: @escaping CounterDownloadSignals.Inspect
    ) throws -> CounterBackupService {
        let snapshot = try CounterBackupSnapshot.read(from: session.composition.modelContainer, principal: "qa")
        return CounterBackupService(
            principal: "qa",
            authorized: { true },
            read: { snapshot },
            makeDestination: { try .inMemory(for: .franAlonso) },
            inspectDownload: inspect
        )
    }

    private func select(_ url: URL, in transfer: CounterTransferViewModel) async {
        transfer.choose()
        transfer.selected(.success([url]))
        await transfer.perform()
    }

    private func configure(_ auto: CounterAutomaticBackupViewModel, _ copies: URL, _ keys: URL) {
        auto.start()
        for folder in [copies, keys] {
            auto.choose()
            auto.selected(.success([folder]))
        }
    }

    private func files(_ folder: URL) throws -> [URL] {
        try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
    }

    private func addUnit(in session: DemoTestSession) throws {
        let movement = try PrepareStockAdjustmentUseCase()(
            id: StockMovementID(rawValue: viewModelUUID(2221)),
            productID: DevelopDemoProductScenario.primaryProductID,
            quantityDelta: 1,
            reason: "Synthetic receipt",
            occurredAt: Date(timeIntervalSince1970: 1_790_641_000)
        )
        _ = try StockLocalDataSource().append(movement, in: ModelContext(session.composition.modelContainer))
    }

    private func withFolders(
        _ run: @MainActor (DemoTestSession, CounterBackupViewModel, URL, URL) async throws -> Void
    ) async throws {
        let root = try BillingMaterializationPersistenceFixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: root) }
        let folders = ["copies", "keys"].map { root.appending(component: $0, directoryHint: .isDirectory) }
        for folder in folders {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false)
        }
        let session = try await DemoTestSession.make(configuration: .counter)
        defer { session.observation.cancel() }
        let model = try #require(session.composition.dependencies.makeCounterBackup?())
        try await run(session, model, folders[0], folders[1])
    }
}
#endif
