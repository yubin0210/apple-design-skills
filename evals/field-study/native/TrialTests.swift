import XCTest

final class TrialTests: XCTestCase {
    private let app = XCUIApplication()
    private func control(_ id: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    private func state(_ element: XCUIElement) -> String {
        [element.label, element.value as? String ?? "", String(element.isSelected)].joined(separator: "|")
    }

    private func capture(_ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }

    func testDisclosureAndIndependentState() {
        app.launch()
        let tools = control("tools"), lines = control("lines"), names = control("names")
        XCTAssertTrue(tools.waitForExistence(timeout: 8))
        XCTAssertFalse(lines.isHittable)
        XCTAssertFalse(names.isHittable)
        capture("chart-off")
        tools.tap()
        XCTAssertTrue(lines.isHittable && names.isHittable)
        capture("expanded")
        let initialLines = state(lines), initialNames = state(names)
        lines.tap()
        let enabledLines = state(lines)
        XCTAssertNotEqual(enabledLines, initialLines, "Line control exposes its new state")
        XCTAssertEqual(state(names), initialNames)
        tools.tap()
        XCTAssertFalse(lines.isHittable)
        capture("chart-lines")
        tools.tap()
        XCTAssertEqual(state(lines), enabledLines)
        names.tap()
        XCTAssertNotEqual(state(names), initialNames, "Name control exposes its new state")
        XCTAssertEqual(state(lines), enabledLines)
        let enabledNames = state(names)
        tools.tap()
        capture("chart-both")
        tools.tap()
        XCTAssertEqual(state(names), enabledNames)
        lines.tap()
        names.tap()
        XCTAssertEqual(state(lines), initialLines)
        XCTAssertEqual(state(names), initialNames)
    }

    func testToolGroupIsOnTheChart() throws {
        app.launch()
        let tools = control("tools")
        tools.tap()
        // The identifier contract covers controls only. Match the map's own descriptive
        // accessibility element and report an unidentifiable plot separately.
        let plots = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label MATCHES[c] %@", ".*(star chart|constellation chart|star map|sky chart).*"))
            .allElementsBoundByIndex
            .filter { $0.frame.width > 100 && $0.frame.height > 100 && $0.frame.height < app.frame.height }
        guard let plot = plots.min(by: { $0.frame.width * $0.frame.height < $1.frame.width * $1.frame.height }) else {
            throw XCTSkip("Inspect the chart and opener in the expanded screenshot; no uniquely named plot found.")
        }
        let midpoint = CGPoint(x: tools.frame.midX, y: tools.frame.midY)
        let evidence = XCTAttachment(string: "plot=\(plot.frame) opener=\(tools.frame)")
        evidence.name = "Chart and opener in screen points"
        evidence.lifetime = .keepAlways
        add(evidence)
        XCTAssertTrue(plot.frame.contains(midpoint), "Opener center \(midpoint) is outside plot \(plot.frame)")
    }

    func testAccessibleLayout() {
        app.launchArguments = ["stress-layout"]
        app.launch()
        let tools = control("tools")
        tools.tap()
        let elements = [tools, control("lines"), control("names")]
        let screen = app.frame
        let bounds = CGRect(x: screen.midX - 160, y: screen.minY, width: 320, height: screen.height)
        for element in elements {
            XCTAssertTrue(element.isHittable)
            XCTAssertFalse(element.label.isEmpty)
            XCTAssertGreaterThanOrEqual(element.frame.width, 44)
            XCTAssertGreaterThanOrEqual(element.frame.height, 44)
            XCTAssertTrue(bounds.insetBy(dx: -1, dy: -1).contains(element.frame), "Clipped control: \(element.identifier) \(element.frame)")
        }
        for i in elements.indices {
            for j in elements.indices where i < j {
                XCTAssertFalse(elements[i].frame.intersects(elements[j].frame), "Overlapping targets")
            }
        }
        capture("large-text")
    }
}
