//
//  PrivacyManifestTests.swift
//  NukeMathTests
//
//  Created by Matthew Lonis on 12/28/26.
//

import Foundation
import Testing

struct PrivacyManifestTests {
    /// The parts of PrivacyInfo.xcprivacy that App Store Connect checks for this app.
    private struct Manifest: Decodable {
        struct AccessedAPI: Decodable {
            let NSPrivacyAccessedAPIType: String
            let NSPrivacyAccessedAPITypeReasons: [String]
        }

        let NSPrivacyTracking: Bool
        let NSPrivacyAccessedAPITypes: [AccessedAPI]
    }

    /// These tests run inside the app, so `Bundle.main` is the app bundle. This fails if the manifest isn't in it.
    @Test func appBundleDeclaresUserDefaults() throws {
        let url = try #require(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let manifest = try PropertyListDecoder().decode(Manifest.self, from: Data(contentsOf: url))

        #expect(!manifest.NSPrivacyTracking)
        #expect(manifest.NSPrivacyAccessedAPITypes.map(\.NSPrivacyAccessedAPIType) == [
            "NSPrivacyAccessedAPICategoryUserDefaults",
        ])
        #expect(manifest.NSPrivacyAccessedAPITypes.first?.NSPrivacyAccessedAPITypeReasons == ["CA92.1"])
    }
}
