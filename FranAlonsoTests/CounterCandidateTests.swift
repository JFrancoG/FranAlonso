import Foundation
import Testing

@testable import FranAlonso

@Suite("Counter build and privacy boundaries")
struct CounterCandidateTests {
    @Test(arguments: [
        "NSFaceIDUsageDescription",
        "NSMicrophoneUsageDescription",
        "NSSpeechRecognitionUsageDescription"
    ])
    func permissionDescriptionsShipInBothLanguages(_ key: String) throws {
        let base = try #require(Bundle.main.infoDictionary?[key] as? String)
        let spanish = try description(key, language: "es")
        let english = try description(key, language: "en")
        #expect(base == spanish)
        #expect(!spanish.isEmpty)
        #expect(!english.isEmpty)
        #expect(english != spanish)
    }

    @Test
    func automaticCrashCollectionIsDisabledInTheAppBundle() {
        #expect(Bundle.main.infoDictionary?["FirebaseCrashlyticsCollectionEnabled"] as? Bool == false)
    }

    @Test(arguments: [
        "--franalonso-demo-clients",
        "--franalonso-demo-clients-response-lost",
        "--franalonso-demo-workday",
        "--franalonso-demo-counter",
        "--franalonso-demo-counter-practice",
        "--franalonso-auth-fixture-signed-out",
        "--franalonso-auth-fixture-restored-session",
        "--franalonso-auth-fixture-local-access-denied",
        "--franalonso-auth-fixture-observation-failed",
        "--franalonso-clients-fixture-observation-error"
    ])
    func productionCannotSelectAnIsolatedRoute(_ argument: String) {
        let plan = ApplicationLaunchPlan.resolve(
            appEnvironment: "production",
            bundleIdentifier: "com.plusprojects.FranAlonso",
            arguments: ["/test/app", argument]
        )
#if FRANALONSO_AUTH_FIXTURE
        #expect(plan == .invalidFixtureConfiguration)
#else
        #expect(plan == .live)
#endif
    }

    private func description(_ key: String, language: String) throws -> String {
        let resources = try #require(Bundle.main.resourceURL)
        let file = resources.appending(path: "\(language).lproj/InfoPlist.strings")
        let strings = try PropertyListDecoder().decode([String: String].self, from: Data(contentsOf: file))
        let value = try #require(strings[key])
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
