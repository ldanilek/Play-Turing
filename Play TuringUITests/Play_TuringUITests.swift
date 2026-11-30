import XCTest

@MainActor
final class Play_TuringUITests: XCTestCase {
    func testSaveSecondRuleAfterSteppingAllOn() {
        let app = XCUIApplication()
        app.launchArguments = ["-All On", "()"]
        app.launch()

        app.buttons["level-row-0-cell-3"].tap()
        XCTAssertTrue(app.navigationBars["All On"].waitForExistence(timeout: 5))
        app.buttons["Add Rule"].tap()
        let editor = app.navigationBars["Edit Rule"]
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["rule-read-cell-1"].label, "0")
        app.buttons["rule-write-cell-2"].tap()
        app.buttons["Save"].tap()
        XCTAssertTrue(editor.waitForNonExistence(timeout: 5))

        app.buttons["machine-cell-0"].tap()
        app.buttons["Add Rule"].tap()
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["rule-read-cell-1"].label, "1")
        app.buttons["Save"].tap()
        XCTAssertTrue(editor.waitForNonExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Play"].isHittable)
    }

    func testLaunchAndOpenChallengeFromSelector() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Select Level"].waitForExistence(timeout: 5))
        let level = app.buttons["level-row-0-cell-1"]
        XCTAssertTrue(level.isHittable)
        level.tap()

        XCTAssertTrue(app.navigationBars["Go Right"].waitForExistence(timeout: 5))
        app.navigationBars["Go Right"].buttons["Levels"].tap()
        XCTAssertTrue(app.navigationBars["Select Level"].waitForExistence(timeout: 5))
    }

    func testSettingsReturnsToSelectorUsingNavigationBackButton() {
        let app = XCUIApplication()
        app.launch()

        let selector = app.navigationBars["Select Level"]
        XCTAssertTrue(selector.waitForExistence(timeout: 5))
        selector.buttons["Settings"].tap()
        let settings = app.navigationBars["Settings"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Button"].exists)
        settings.buttons["Levels"].tap()
        XCTAssertTrue(selector.waitForExistence(timeout: 5))
    }

    func testAddRuleAndRunMachine() {
        let app = XCUIApplication()
        app.launchArguments = ["-Getting Started", "()"]
        app.launch()

        app.buttons["level-row-0-cell-0"].tap()
        XCTAssertTrue(app.navigationBars["Getting Started"].waitForExistence(timeout: 5))

        app.buttons["Add Rule"].tap()
        XCTAssertTrue(app.navigationBars["Edit Rule"].waitForExistence(timeout: 5))
        let writeCell = app.buttons["rule-write-cell-0"]
        writeCell.tap()
        XCTAssertEqual(writeCell.label, "1")
        app.buttons["Save"].tap()

        let play = app.buttons["Play"]
        XCTAssertTrue(play.waitForExistence(timeout: 5))
        let savedRule = XCTAttachment(screenshot: app.screenshot())
        savedRule.name = "Saved rule before running"
        savedRule.lifetime = .keepAlways
        add(savedRule)
        play.tap()
        XCTAssertTrue(app.alerts["Challenge completed with accuracy 100%"].waitForExistence(timeout: 10))
    }
}
