import XCTest

final class PreferenceTests: XCTestCase {
    func testSystemPreferencesAndControls() {
        let app = XCUIApplication()
        app.launchArguments = ["read-system-preferences"]
        app.launch()
        let probe = app.staticTexts["system-preferences"]
        XCTAssertTrue(probe.waitForExistence(timeout: 6))
        XCTAssertEqual(probe.label, "motion=true transparency=true")
        let buttons = app.descendants(matching: .any)
        buttons["tools"].tap()
        buttons["lines"].tap()
        buttons["names"].tap()
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = "reduced"
        shot.lifetime = .keepAlways
        add(shot)
        buttons["tools"].tap()
        XCTAssertFalse(buttons["lines"].isHittable)
    }
}
