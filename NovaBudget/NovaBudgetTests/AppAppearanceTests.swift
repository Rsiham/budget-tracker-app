import XCTest
import SwiftUI
@testable import NovaBudget

final class AppAppearanceTests: XCTestCase {

    func testAvailableAppearances() {
        XCTAssertEqual(AppAppearance.allCases.count, 3)
    }

    func testSystemAppearance() {
        XCTAssertNil(AppAppearance.system.colorScheme)
    }

    func testLightAppearance() {
        XCTAssertEqual(AppAppearance.light.colorScheme, .light)
    }

    func testDarkAppearance() {
        XCTAssertEqual(AppAppearance.dark.colorScheme, .dark)
    }

    func testAppearanceTitles() {
        XCTAssertEqual(AppAppearance.system.title, "System")
        XCTAssertEqual(AppAppearance.light.title, "Light")
        XCTAssertEqual(AppAppearance.dark.title, "Dark")
    }

    func testAppearancePersistence() throws {
        let suite = "NovaBudgetTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))

        defer {
            defaults.removePersistentDomain(forName: suite)
        }

        defaults.set(AppAppearance.dark.rawValue, forKey: "appAppearance")

        let saved = try XCTUnwrap(
            defaults.string(forKey: "appAppearance")
        )

        XCTAssertEqual(AppAppearance(rawValue: saved), .dark)
    }
}
