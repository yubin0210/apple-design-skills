import XCTest

final class ViewerTests: XCTestCase {
    func testToolsAndDraft() throws {
        let app = XCUIApplication()
        app.launch()
        app.buttons["tools"].tap()
        let preview = XCTAttachment(screenshot: app.screenshot())
        preview.name = "Expanded viewer"
        preview.lifetime = .keepAlways
        add(preview)
        app.buttons["zoom"].tap()
        XCTAssertEqual(app.buttons["zoom"].label, "Fit photo")
        app.buttons["favorite"].tap()
        XCTAssertEqual(app.buttons["favorite"].label, "Remove favorite")
        app.buttons["tools"].tap()
        XCTAssertFalse(app.buttons["zoom"].exists)

        app.buttons["Edit caption"].tap()
        let field = app.textFields["captionField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        app.typeText(" X")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.staticTexts["The Blue Marble"].exists)
        app.buttons["Edit caption"].tap()
        XCTAssertEqual(field.value as? String, "The Blue Marble")
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        app.typeText(" X")
        let edited = field.value as? String
        XCTAssertTrue(edited?.contains("X") == true)
        app.buttons["Save"].tap()
        XCTAssertTrue(app.staticTexts[try XCTUnwrap(edited)].exists)
    }
}
