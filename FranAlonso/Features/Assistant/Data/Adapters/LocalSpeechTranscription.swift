import AVFAudio
import Foundation
import Speech

/// Transcribes one bounded, already stopped recording. No files, asset requests or server recognizers.
struct LocalSpeechTranscription {
    static func check(locale: Locale) async throws -> Locale {
        guard SpeechTranscriber.isAvailable else { throw DictationFailure.unavailable }
        guard let supported = await SpeechTranscriber.supportedLocale(equivalentTo: locale) else {
            throw DictationFailure.language
        }
        let modules = modules(for: SpeechTranscriber(locale: supported, preset: .transcription))
        guard await AssetInventory.status(forModules: modules) == .installed else { throw DictationFailure.assets }
        return supported
    }

    private static func modules(for transcriber: SpeechTranscriber) -> [any SpeechModule] {
        let detector = SpeechDetector(detectionOptions: .init(sensitivityLevel: .medium), reportResults: false)
        return [detector, transcriber]
    }

    @concurrent
    static func transcribe(
        _ audio: AsyncThrowingStream<AVReadOnlyAudioPCMBuffer, any Error>,
        locale: Locale
    ) async throws -> String {
        try Task.checkCancellation()
        let transcriber = SpeechTranscriber(locale: locale, preset: .transcription)
        let modules = modules(for: transcriber)
        guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: modules) else {
            throw DictationFailure.unavailable
        }
        let inputs = try await converted(audio, format: format)
        try Task.checkCancellation()
        let analyzer = SpeechAnalyzer(modules: modules)
        return try await withTaskCancellationHandler {
            async let text = collect(transcriber)
            do {
                try await analyzer.start(inputSequence: inputs)
                try await analyzer.finalizeAndFinishThroughEndOfInput()
                return try await text
            } catch {
                await analyzer.cancelAndFinishNow()
                throw error
            }
        } onCancel: {
            Task { await analyzer.cancelAndFinishNow() }
        }
    }

    private static func collect(_ transcriber: SpeechTranscriber) async throws -> String {
        var transcript = ""
        for try await result in transcriber.results where result.isFinal {
            try Task.checkCancellation()
            transcript += String(result.text.characters)
            guard transcript.count <= 400 else { throw DictationFailure.tooLong }
        }
        return try DictationEvidence.checked(transcript)
    }

    private static func converted(
        _ audio: AsyncThrowingStream<AVReadOnlyAudioPCMBuffer, any Error>,
        format: AVAudioFormat
    ) async throws -> AsyncStream<AnalyzerInput> {
        var converter: AVAudioConverter?
        let pair = AsyncStream<AnalyzerInput>.makeStream(bufferingPolicy: .bufferingOldest(1025))
        defer { pair.continuation.finish() }
        for try await buffer in audio {
            try Task.checkCancellation()
            let pcm = AVAudioPCMBuffer(copying: buffer)
            if converter == nil {
                converter = AVAudioConverter(from: pcm.format, to: format)
                converter?.primeMethod = .none
            }
            guard let converter, converter.inputFormat == pcm.format else { throw DictationFailure.interrupted }
            try convert(pcm, using: converter, into: pair.continuation)
        }
        try Task.checkCancellation()
        guard let converter else { throw DictationFailure.unclear }
        try convert(nil, using: converter, into: pair.continuation)
        return pair.stream
    }

    /// The converter may request input repeatedly. Supply each PCM buffer exactly once and drain at end.
    private static func convert(
        _ buffer: AVAudioPCMBuffer?,
        using converter: AVAudioConverter,
        into continuation: AsyncStream<AnalyzerInput>.Continuation
    ) throws {
        let ratio = converter.outputFormat.sampleRate / converter.inputFormat.sampleRate
        let capacity = AVAudioFrameCount(ceil(Double(buffer?.frameLength ?? 0) * ratio)) + 1024
        var supplied = false
        while true {
            try Task.checkCancellation()
            guard let output = AVAudioPCMBuffer(pcmFormat: converter.outputFormat, frameCapacity: capacity) else {
                throw DictationFailure.unavailable
            }
            var error: NSError?
            let status = converter.convert(to: output, error: &error) { _, flag in
                guard let buffer else {
                    flag.pointee = .endOfStream
                    return nil
                }
                guard !supplied else {
                    flag.pointee = .noDataNow
                    return nil
                }
                supplied = true
                flag.pointee = .haveData
                return buffer
            }
            guard error == nil, status != .error else { throw DictationFailure.unavailable }
            if output.frameLength > 0, case .dropped = continuation.yield(AnalyzerInput(buffer: output)) {
                throw DictationFailure.tooLong
            }
            if status != .haveData || output.frameLength == 0 { return }
        }
    }
}
