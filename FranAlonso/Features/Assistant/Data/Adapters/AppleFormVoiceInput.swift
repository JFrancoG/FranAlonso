import AVFAudio
import Foundation

/// A single app-wide microphone lease. No audio is opened until the explicit foreground request.
/// Audio remains in a bounded queue and is transcribed only after the hardware has stopped.
@MainActor
final class AppleFormVoiceInput: FormVoiceInput {
    private struct Recording {
        let engine: AVAudioEngine
        let locale: Locale
        let buffers: AsyncThrowingStream<AVReadOnlyAudioPCMBuffer, any Error>
        let continuation: AsyncThrowingStream<AVReadOnlyAudioPCMBuffer, any Error>.Continuation
    }

    private var owner: UUID?
    private var recording: Recording?
    private var interruption: Task<Void, Never>?
    private var deadline: Task<Void, Never>?
    private var restoreAudio: (() -> Void)?

    nonisolated init() {}

    var hasPermission: Bool { AVAudioApplication.shared.recordPermission == .granted }

    func begin(id: UUID, locale: Locale) async throws {
        guard owner == nil else { throw DictationFailure.busy }
        owner = id
        do {
            let supported = try await LocalSpeechTranscription.check(locale: locale)
            try checkLease(id)
            guard await AVAudioApplication.requestRecordPermission() else { throw DictationFailure.permission }
            try checkLease(id)
            guard hasPermission else { throw DictationFailure.permission }
            try record(id: id, locale: supported)
        } catch {
            cancel(id: id)
            throw error
        }
    }

    func isRecording(id: UUID) -> Bool {
        owner == id && hasPermission && recording?.engine.isRunning == true
    }

    func finish(id: UUID) async throws -> String {
        guard isRecording(id: id), let recording else {
            cancel(id: id)
            throw DictationFailure.interrupted
        }
        stop()
        defer { cancel(id: id) }
        let result = try await LocalSpeechTranscription.transcribe(recording.buffers, locale: recording.locale)
        try checkLease(id)
        guard hasPermission else { throw DictationFailure.permission }
        return result
    }

    func cancel(id: UUID) {
        guard owner == id else { return }
        owner = nil
        stop()
    }

    private func checkLease(_ id: UUID) throws {
        try Task.checkCancellation()
        guard owner == id else { throw DictationFailure.interrupted }
    }

    private func record(id: UUID, locale: Locale) throws {
        let session = AVAudioSession.sharedInstance()
        let category = session.category
        let mode = session.mode
        let options = session.categoryOptions
        restoreAudio = {
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
            try? session.setCategory(category, mode: mode, options: options)
        }
        try session.setCategory(.playAndRecord, mode: .measurement)
        try session.setActive(true)
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        let pair = AsyncThrowingStream<AVReadOnlyAudioPCMBuffer, any Error>.makeStream(
            bufferingPolicy: .bufferingOldest(1024)
        )
        let continuation = pair.continuation
        guard format.sampleRate > 0, format.channelCount > 0 else { throw DictationFailure.unavailable }
        try input.installAudioTap(onBus: 0, bufferSize: 2048, format: format) { buffer, _ in
            if case .dropped = continuation.yield(buffer) {
                continuation.finish(throwing: DictationFailure.tooLong)
            }
        }
        recording = Recording(engine: engine, locale: locale, buffers: pair.stream, continuation: continuation)
        let events = NotificationCenter.default.notifications(named: AVAudioSession.interruptionNotification)
        interruption = Task { [weak self] in
            for await _ in events {
                self?.cancel(id: id)
                return
            }
        }
        deadline = Task { [weak self] in
            do {
                try await Task.sleep(for: .seconds(20))
                self?.cancel(id: id)
            } catch {}
        }
        try engine.start()
    }

    private func stop() {
        deadline?.cancel()
        deadline = nil
        interruption?.cancel()
        interruption = nil
        defer {
            restoreAudio?()
            restoreAudio = nil
        }
        guard let recording else { return }
        self.recording = nil
        recording.engine.stop()
        recording.engine.inputNode.removeTap(onBus: 0)
        recording.continuation.finish()
    }
}
