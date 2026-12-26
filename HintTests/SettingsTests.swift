import XCTest
@testable import Hint

final class SettingsTests: XCTestCase {
    func testExistingPreferencesAndDurationSurviveReload() throws {
        let name = "HintTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }

        // A pre-upgrade installation has no DisplayDuration key.
        defaults.set(1200, forKey: "NotificationInterval")
        defaults.set(true, forKey: "Shuffle")
        let settings = Settings(defaults)
        XCTAssertEqual(settings.displayDuration, 8)
        for seconds in [15, 30, 60, 0, 8] {
            settings.displayDuration = seconds
            let reloaded = Settings(defaults)
            XCTAssertEqual(reloaded.displayDuration, seconds)
            XCTAssertEqual(reloaded.interval, 1200)
            XCTAssertTrue(reloaded.shuffle)
        }
    }

    func testInvalidPreferenceDoesNotLeaveWindowOpen() throws {
        let name = "HintTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let settings = Settings(defaults)
        for invalid in ["invalid", false, -1, 0.5, 42] as [Any] {
            defaults.set(invalid, forKey: "DisplayDuration")
            XCTAssertEqual(settings.displayDuration, 8)
        }
    }
}
