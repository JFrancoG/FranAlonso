import Foundation
import Testing
import UIKit

@Suite("Build environment configuration")
struct BuildEnvironmentConfigurationTests {
    @Test
    func standalonePracticeHasOnlyAnIsolatedDevelopmentBuild() throws {
        let path = "Practice/FranPractica.xcodeproj"
        let project = try repositoryFile(at: "\(path)/project.pbxproj")
        let settings = try repositoryFile(at: "Practice/Practice.xcconfig")
        let guardSource = try repositoryFile(at: "Practice/PracticeBuildGuard.swift")
        let scheme = try repositoryFile(at: "\(path)/xcshareddata/xcschemes/FranPractica.xcscheme")
        let regular = try repositoryFile(at: "FranAlonso.xcodeproj/project.pbxproj")
        let lock = "project.xcworkspace/xcshareddata/swiftpm/Package.resolved"

        #expect(occurrenceCount(of: "isa = PBXNativeTarget;", in: project) == 1)
        #expect(occurrenceCount(of: "isa = XCBuildConfiguration;", in: project) == 2)
        #expect(occurrenceCount(of: "name = \"Debug-Develop\";", in: project) == 2)
        #expect(!project.contains("PBXShellScriptBuildPhase"))
        #expect(!project.contains("GoogleService-Info"))
        #expect(project.contains("PracticeBuildGuard.swift in Sources"))
        #expect(guardSource.contains("#error"))
        #expect(settings.contains("PRODUCT_BUNDLE_IDENTIFIER = com.plusprojects.FranAlonso.develop.practice"))
        #expect(settings.contains("TARGETED_DEVICE_FAMILY = 2"))
        #expect(settings.contains("DEBUG FRANALONSO_AUTH_FIXTURE FRANALONSO_COUNTER_PRACTICE"))
        #expect(settings.contains("CODE_SIGN_STYLE = Automatic"))
        #expect(!settings.contains("DEVELOPMENT_TEAM"))
        #expect(!settings.contains("PROVISIONING_PROFILE"))
        #expect(!project.contains("DEVELOPMENT_TEAM"))
        #expect(project.contains("membershipExceptions = (Resources/InfoPlist.xcstrings,);"))
        #expect(settings.contains("INFOPLIST_KEY_CFBundleDisplayName = Fran Práctica"))
        #expect(!regular.contains("FRANALONSO_COUNTER_PRACTICE"))
        #expect(!scheme.contains("CommandLineArgument"))
        #expect(!scheme.contains("ArchiveAction"))
        #expect(scheme.contains("buildForArchiving = \"NO\""))
        let mainLock = try repositoryData(at: "FranAlonso.xcodeproj/\(lock)")
        #expect(try repositoryData(at: "\(path)/\(lock)") == mainLock)
    }

    @Test
    func practiceSharesPermissionPromptsWithoutSharingTheAppName() throws {
        let decoder = JSONDecoder()
        let mainData = try repositoryData(at: "FranAlonso/Resources/InfoPlist.xcstrings")
        let practiceData = try repositoryData(at: "Practice/Resources/InfoPlist.xcstrings")
        let main = try decoder.decode(BundleStrings.self, from: mainData)
        let practice = try decoder.decode(BundleStrings.self, from: practiceData)

        for key in ["NSMicrophoneUsageDescription", "NSSpeechRecognitionUsageDescription", "NSFaceIDUsageDescription"] {
            for language in ["es", "en"] {
                let text = try #require(main.strings[key]?.localizations[language]?.stringUnit.value)
                #expect(practice.strings[key]?.localizations[language]?.stringUnit.value == text)
            }
        }
        let name = try #require(practice.strings["CFBundleDisplayName"])
        #expect(name.shouldTranslate == false)
        #expect(name.localizations["es"]?.stringUnit.value == "Fran Práctica")
    }

    @Test("The hosted application identifies an approved environment and bundle")
    func hostedApplicationIdentifiesAnApprovedEnvironmentAndBundle() throws {
        let environment = try #require(Bundle.main.object(forInfoDictionaryKey: "AppEnvironment") as? String)
        let bundleIdentifier = try #require(Bundle.main.bundleIdentifier)
        let displayName = try #require(Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String)

        switch environment {
        case "develop":
            #expect(bundleIdentifier == "com.plusprojects.FranAlonso.develop")
            #expect(displayName == "Fran DEV")
        case "production":
            #expect(bundleIdentifier == "com.plusprojects.FranAlonso")
            #expect(displayName == "Fran Alonso")
        default:
            Issue.record("Unexpected AppEnvironment: \(environment)")
        }
    }

    @Test("The bundled Firebase configuration belongs to the hosted application")
    func bundledFirebaseConfigurationBelongsToHostedApplication() throws {
        let configurationURL = try #require(Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist"))
        let configuration = try PropertyListDecoder().decode(
            FirebaseServiceConfiguration.self,
            from: Data(contentsOf: configurationURL)
        )

        #expect(configuration.bundleIdentifier == Bundle.main.bundleIdentifier)
        #expect(configuration.projectIdentifier == "agendapeluqueria-3155f")
    }

    @Test("The hosted application uses the device-specific orientation policy")
    @MainActor
    func hostedApplicationUsesDeviceSpecificOrientationPolicy() throws {
        let orientations = try #require(
            Bundle.main.object(forInfoDictionaryKey: "UISupportedInterfaceOrientations") as? [String]
        )
        let expectedOrientations: Set<String> = if UIDevice.current.userInterfaceIdiom == .pad {
            [
                "UIInterfaceOrientationLandscapeLeft",
                "UIInterfaceOrientationLandscapeRight",
                "UIInterfaceOrientationPortrait",
                "UIInterfaceOrientationPortraitUpsideDown"
            ]
        } else {
            ["UIInterfaceOrientationPortrait"]
        }

        #expect(Set(orientations) == expectedOrientations)
    }

    @Test("The build phase rejects Firebase configuration from another project")
    func buildPhaseRejectsFirebaseConfigurationFromAnotherProject() throws {
        let project = try repositoryFile(at: "FranAlonso.xcodeproj/project.pbxproj")

        #expect(project.contains("configured_project_identifier"))
        #expect(project.contains("\\\"${configured_project_identifier}\\\" != \\\"${FIREBASE_PROJECT_ID}\\\""))
    }

    @Test("The project defines the complete environment configuration matrix")
    func projectDefinesTheCompleteEnvironmentConfigurationMatrix() throws {
        let project = try repositoryFile(at: "FranAlonso.xcodeproj/project.pbxproj")

        for configuration in [
            "Debug-Develop",
            "Release-Develop",
            "Debug-Production",
            "Release-Production"
        ] {
            #expect(occurrenceCount(of: "name = \"\(configuration)\";", in: project) == 3)
        }

        #expect(!project.contains("name = Debug;"))
        #expect(!project.contains("name = Release;"))
        #expect(
            occurrenceCount(
                of: "/* Configuration/BuildSettings/Develop.xcconfig */;",
                in: project
            ) == 2
        )
        #expect(
            occurrenceCount(
                of: "/* Configuration/BuildSettings/Production.xcconfig */;",
                in: project
            ) == 2
        )

        #expect(occurrenceCount(of: "defaultConfigurationName = \"Release-Production\";", in: project) == 3)
    }

    @Test("Every app configuration keeps iPhone portrait-only and iPad adaptive")
    func projectDefinesDeviceSpecificOrientationPolicy() throws {
        let project = try repositoryFile(at: "FranAlonso.xcodeproj/project.pbxproj")
        let appConfigurationIDs = [
            "E08BC64D2FDB2B72008EECFF",
            "E08BC64E2FDB2B72008EECFF",
            "E0C0D012300F000100000001",
            "E0C0D013300F000100000001"
        ]
        let iPhoneOrientations = "INFOPLIST_KEY_UISupportedInterfaceOrientations = UIInterfaceOrientationPortrait;"
        let iPhoneOrientationKey = "INFOPLIST_KEY_UISupportedInterfaceOrientations = "
        let iPadOrientationValues = [
            "UIInterfaceOrientationLandscapeLeft",
            "UIInterfaceOrientationLandscapeRight",
            "UIInterfaceOrientationPortrait",
            "UIInterfaceOrientationPortraitUpsideDown"
        ].joined(separator: " ")
        let iPadOrientations =
            "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = "
            + String(reflecting: iPadOrientationValues)
            + ";"
        let iPadOrientationKey = "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = "

        for configurationID in appConfigurationIDs {
            let settings = String(buildSettings(configurationID: configurationID, in: project))

            #expect(!settings.isEmpty)
            #expect(occurrenceCount(of: iPhoneOrientations, in: settings) == 1)
            #expect(occurrenceCount(of: iPhoneOrientationKey, in: settings) == 1)
            #expect(occurrenceCount(of: iPadOrientations, in: settings) == 1)
            #expect(occurrenceCount(of: iPadOrientationKey, in: settings) == 1)
        }

        #expect(occurrenceCount(of: iPhoneOrientations, in: project) == 4)
        #expect(occurrenceCount(of: iPhoneOrientationKey, in: project) == 4)
        #expect(occurrenceCount(of: iPadOrientations, in: project) == 4)
        #expect(occurrenceCount(of: iPadOrientationKey, in: project) == 4)
    }

    @Test("Shared schemes map every action to their own environment")
    func sharedSchemesMapEveryActionToTheirOwnEnvironment() throws {
        try verifyScheme(
            named: "FranAlonso-Develop",
            debugConfiguration: "Debug-Develop",
            releaseConfiguration: "Release-Develop"
        )
        try verifyScheme(
            named: "FranAlonso-Production",
            debugConfiguration: "Debug-Production",
            releaseConfiguration: "Release-Production"
        )
    }

    @Test("Environment xcconfig files select distinct bundles and Firebase plists")
    func environmentConfigurationsSelectDistinctBundlesAndFirebasePlists() throws {
        let develop = try repositoryFile(at: "Configuration/BuildSettings/Develop.xcconfig")
        let production = try repositoryFile(at: "Configuration/BuildSettings/Production.xcconfig")

        #expect(develop.contains("APP_ENVIRONMENT = develop"))
        #expect(develop.contains("FIREBASE_PROJECT_ID = agendapeluqueria-3155f"))
        #expect(develop.contains("PRODUCT_BUNDLE_IDENTIFIER = com.plusprojects.FranAlonso.develop"))
        #expect(
            develop.contains(
                "FIREBASE_CONFIG_PATH = $(PROJECT_DIR)/Configuration/Firebase/Develop/GoogleService-Info.plist"
            )
        )

        #expect(production.contains("APP_ENVIRONMENT = production"))
        #expect(production.contains("FIREBASE_PROJECT_ID = agendapeluqueria-3155f"))
        #expect(production.contains("PRODUCT_BUNDLE_IDENTIFIER = com.plusprojects.FranAlonso"))
        #expect(
            production.contains(
                "FIREBASE_CONFIG_PATH = $(PROJECT_DIR)/Configuration/Firebase/Production/GoogleService-Info.plist"
            )
        )
    }

    @Test("Environment configurations select distinct primary app icons")
    func environmentConfigurationsSelectDistinctPrimaryAppIcons() throws {
        let develop = try repositoryFile(at: "Configuration/BuildSettings/Develop.xcconfig")
        let production = try repositoryFile(at: "Configuration/BuildSettings/Production.xcconfig")
        let project = try repositoryFile(at: "FranAlonso.xcodeproj/project.pbxproj")

        #expect(develop.contains("ASSETCATALOG_COMPILER_APPICON_NAME = franalonso-develop"))
        #expect(production.contains("ASSETCATALOG_COMPILER_APPICON_NAME = franalonso"))
        #expect(!project.contains("ASSETCATALOG_COMPILER_APPICON_NAME"))

        let productionFill = "extended-srgb:0.00000,0.53333,1.00000,1.00000"
        let developFill = "extended-srgb:0.30196,0.72157,0.96078,1.00000"
        let productionIcon = try repositoryFile(at: "FranAlonso/Resources/franalonso.icon/icon.json")
        let developIcon = try repositoryFile(at: "FranAlonso/Resources/franalonso-develop.icon/icon.json")

        #expect(productionIcon.contains(productionFill))
        #expect(developIcon.contains(developFill))
        #expect(
            productionIcon.replacingOccurrences(
                of: productionFill,
                with: developFill
            ).trimmingCharacters(in: .whitespacesAndNewlines)
                == developIcon.trimmingCharacters(in: .whitespacesAndNewlines)
        )

        for assetName in ["FranAlonsoIconBack.png", "FranAlonsoIconFront.png"] {
            let productionAsset = try repositoryData(at: "FranAlonso/Resources/franalonso.icon/Assets/\(assetName)")
            let developAsset = try repositoryData(
                at: "FranAlonso/Resources/franalonso-develop.icon/Assets/\(assetName)"
            )

            #expect(productionAsset == developAsset)
        }
    }

    @Test("The authentication fixture compiles only in app and test Debug-Develop targets")
    func authenticationFixtureCompilesOnlyInDebugDevelopTargets() throws {
        let project = try repositoryFile(at: "FranAlonso.xcodeproj/project.pbxproj")
        let fixtureCondition = "FRANALONSO_AUTH_FIXTURE"
        let expectedConfigurations = [
            "E08BC64A2FDB2B72008EECFF": false,
            "E08BC64B2FDB2B72008EECFF": false,
            "E0C0D010300F000100000001": false,
            "E0C0D011300F000100000001": false,
            "E08BC64D2FDB2B72008EECFF": true,
            "E08BC64E2FDB2B72008EECFF": false,
            "E0C0D012300F000100000001": false,
            "E0C0D013300F000100000001": false,
            "E08BC6502FDB2B72008EECFF": true,
            "E08BC6512FDB2B72008EECFF": false,
            "E0C0D014300F000100000001": false,
            "E0C0D015300F000100000001": false
        ]

        #expect(expectedConfigurations.count == 12)
        #expect(buildConfigurationIDs(in: project) == Set(expectedConfigurations.keys))

        for (configurationID, expectsFixture) in expectedConfigurations {
            let settings = buildSettings(configurationID: configurationID, in: project)
            #expect(!settings.isEmpty)
            #expect(settings.contains(fixtureCondition) == expectsFixture)
        }

        for configurationPath in [
            "Configuration/BuildSettings/Develop.xcconfig",
            "Configuration/BuildSettings/Production.xcconfig"
        ] {
            let inheritedSettings = try repositoryFile(at: configurationPath)
            #expect(!inheritedSettings.contains(fixtureCondition))
        }
    }

    @Test("Develop launch arguments are present and disabled by default")
    func developFixtureLaunchArgumentsAreDisabledByDefault() throws {
        let developScheme = try repositoryFile(
            at: "FranAlonso.xcodeproj/xcshareddata/xcschemes/FranAlonso-Develop.xcscheme"
        )
        let productionScheme = try repositoryFile(
            at: "FranAlonso.xcodeproj/xcshareddata/xcschemes/FranAlonso-Production.xcscheme"
        )

        for argument in [
            "--franalonso-auth-fixture-signed-out",
            "--franalonso-auth-fixture-restored-session",
            "--franalonso-auth-fixture-local-access-denied",
            "--franalonso-auth-fixture-observation-failed",
            "--franalonso-clients-fixture-observation-error",
            "--franalonso-demo-clients",
            "--franalonso-demo-clients-response-lost"
        ] {
            #expect(developScheme.contains("argument = \"\(argument)\"\n            isEnabled = \"NO\""))
            #expect(occurrenceCount(of: "argument = \"\(argument)\"", in: developScheme) == 1)
            #expect(!productionScheme.contains(argument))
        }

        let launchStart = try #require(developScheme.range(of: "<LaunchAction")?.lowerBound)
        let launchEnd = try #require(developScheme.range(of: "</LaunchAction>")?.upperBound)
        let launchAction = developScheme[launchStart..<launchEnd]

        for argument in ["--franalonso-demo-clients", "--franalonso-demo-clients-response-lost"] {
            #expect(launchAction.contains("argument = \"\(argument)\""))
        }
    }

    @Test("Fixture implementation files are excluded as complete compilation units")
    func fixtureImplementationFilesAreCompletelyGuarded() throws {
        for relativePath in [
            "FranAlonso/App/Development/DevelopAuthenticationFixture.swift",
            "FranAlonso/App/Development/DevelopDemoComposition.swift",
            "FranAlonso/App/Development/DevelopDemoScenario.swift",
            "FranAlonso/App/Development/DevelopDemoBanner.swift",
            "FranAlonso/Features/Clients/Data/Repositories/DevelopClientErrorRepository.swift",
            "FranAlonso/Features/Authentication/Data/Adapters/DevelopAuthenticationDataSource.swift"
        ] {
            let source = try repositoryFile(at: relativePath)
                .trimmingCharacters(in: .whitespacesAndNewlines)

            #expect(source.hasPrefix("#if FRANALONSO_AUTH_FIXTURE"))
            #expect(source.hasSuffix("#endif"))
        }
    }

    @Test("Every shared fixture seam remains inside its compilation guard")
    func sharedFixtureSeamsRemainInsideCompilationGuard() throws {
        let guardedSeams = [
            (
                "FranAlonso/App/Startup/ApplicationLaunchPlan.swift",
                "case authenticationFixture(DevelopAuthenticationFixture.Configuration)"
            ),
            ("FranAlonso/App/Startup/ApplicationLaunchPlan.swift", "case invalidFixtureConfiguration"),
            ("FranAlonso/App/Startup/ApplicationLaunchPlan.swift", "case demo(DevelopDemoComposition.Configuration)"),
            ("FranAlonso/App/Startup/ApplicationLaunchPlan.swift", "let demoArguments = arguments.filter"),
            (
                "FranAlonso/App/Composition/ApplicationComposition.swift",
                "let authenticationRootViewModel: AuthenticationRootViewModel?"
            ),
            (
                "FranAlonso/App/Composition/ApplicationComposition.swift",
                "let demoConfiguration: DevelopDemoComposition.Configuration?"
            ),
            ("FranAlonso/App/Composition/ApplicationComposition.swift", "makeDemo: @MainActor"),
            ("FranAlonso/App/Startup/AppDelegate.swift", "case fixtureReady"),
            ("FranAlonso/App/Startup/AppDelegate.swift", "case fixtureConfigurationFailed"),
            ("FranAlonso/App/Startup/AppDelegate.swift", "case .authenticationFixture, .demo:"),
            ("FranAlonso/App/Composition/Dependencies/AppDependencies.swift", "static func local("),
            (
                "FranAlonso/App/Composition/Dependencies/AppDependencies.swift",
                "clientRepository injectedClientRepository"
            ),
            (
                "FranAlonso/App/FranAlonsoApp.swift",
                "if let authenticationRootViewModel = composition.authenticationRootViewModel"
            ),
            ("FranAlonso/App/FranAlonsoApp.swift", "if let demoConfiguration = composition.demoConfiguration")
        ]

        for (relativePath, seam) in guardedSeams {
            let source = try repositoryFile(at: relativePath)
            #expect(
                sourceContainsFixtureGuarded(seam, in: source),
                "Expected \(seam) to be excluded outside Debug-Develop"
            )
        }
    }
}

private struct FirebaseServiceConfiguration: Decodable {
    let bundleIdentifier: String
    let projectIdentifier: String

    enum CodingKeys: String, CodingKey {
        case bundleIdentifier = "BUNDLE_ID"
        case projectIdentifier = "PROJECT_ID"
    }
}

private func verifyScheme(named schemeName: String, debugConfiguration: String, releaseConfiguration: String) throws {
    let scheme = try repositoryFile(at: "FranAlonso.xcodeproj/xcshareddata/xcschemes/\(schemeName).xcscheme")
    let normalizedScheme = scheme
        .split(whereSeparator: \.isWhitespace)
        .joined(separator: " ")

    for action in ["TestAction", "LaunchAction", "AnalyzeAction"] {
        #expect(normalizedScheme.contains("<\(action) buildConfiguration = \"\(debugConfiguration)\""))
    }

    for action in ["ProfileAction", "ArchiveAction"] {
        #expect(normalizedScheme.contains("<\(action) buildConfiguration = \"\(releaseConfiguration)\""))
    }
}

private func repositoryFile(at relativePath: String) throws -> String {
    let testsDirectory = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
    let repositoryRoot = testsDirectory.deletingLastPathComponent()
    let fileURL = repositoryRoot.appending(path: relativePath)

    return try String(contentsOf: fileURL, encoding: .utf8)
}

private func repositoryData(at relativePath: String) throws -> Data {
    let testsDirectory = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
    let repositoryRoot = testsDirectory.deletingLastPathComponent()
    let fileURL = repositoryRoot.appending(path: relativePath)

    return try Data(contentsOf: fileURL)
}

private func occurrenceCount(of value: String, in text: String) -> Int {
    text.components(separatedBy: value).count - 1
}

private func buildSettings(configurationID: String, in project: String) -> Substring {
    let startMarker = "\(configurationID) /*"
    guard let start = project.range(of: startMarker)?.lowerBound else { return "" }
    let suffix = project[start...]
    guard let end = suffix.range(of: "\n\t\t};")?.upperBound else { return "" }

    return suffix[..<end]
}

private func buildConfigurationIDs(in project: String) -> Set<String> {
    let lines = project.split(separator: "\n", omittingEmptySubsequences: false)
    var identifiers = Set<String>()

    for index in lines.indices where lines[index].contains("isa = XCBuildConfiguration;") && index > lines.startIndex {
        let header = lines[lines.index(before: index)]
            .trimmingCharacters(in: .whitespaces)
        if let identifier = header.split(separator: " ").first {
            identifiers.insert(String(identifier))
        }
    }

    return identifiers
}

private func sourceContainsFixtureGuarded(_ value: String, in source: String) -> Bool {
    guard let valueRange = source.range(of: value) else { return false }
    let prefix = source[..<valueRange.lowerBound]
    guard let guardRange = prefix.range(
        of: "#if FRANALONSO_AUTH_FIXTURE",
        options: .backwards
    ) else {
        return false
    }

    let lastEnd = prefix.range(of: "#endif", options: .backwards)
    let lastElse = prefix.range(of: "#else", options: .backwards)
    let guardStartsAfterEnd = lastEnd.map {
        guardRange.lowerBound > $0.lowerBound
    } ?? true
    let guardStartsAfterElse = lastElse.map {
        guardRange.lowerBound > $0.lowerBound
    } ?? true

    return guardStartsAfterEnd && guardStartsAfterElse
}

private struct BundleStrings: Decodable {
    let strings: [String: Entry]

    struct Entry: Decodable {
        let shouldTranslate: Bool?
        let localizations: [String: Translation]
    }

    struct Translation: Decodable {
        let stringUnit: Unit
    }

    struct Unit: Decodable {
        let value: String
    }
}
