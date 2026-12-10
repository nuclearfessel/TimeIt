import XCTest

/// End-to-end UI tests for the native iOS app, run on the CI simulator.
/// Launch flags (debug builds only, see ScreenshotHarness.swift):
///   -timeit-reset  wipe saved timers and settings   -timeit-seed  add "Tabata" + "Advanced timer"
final class TimeItUITests: XCTestCase {
    var app: XCUIApplication!
    private var failed = false

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-timeit-reset", "-timeit-seed", "-timeit-theme", "dark"]
        app.launch()
    }

    override func record(_ issue: XCTIssue) {
        failed = true
        super.record(issue)
    }

    /// On failure, leave a screenshot and the element tree where CI can upload them.
    override func tearDown() {
        if failed, let app {
            let dir = "/tmp/timeit-uitests"
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            let safe = name.components(separatedBy: CharacterSet.alphanumerics.inverted).joined(separator: "_")
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(dir)/\(safe).png"))
            try? app.debugDescription.write(toFile: "\(dir)/\(safe).txt", atomically: true, encoding: .utf8)
        }
        super.tearDown()
    }

    // MARK: helpers

    private func button(_ label: String) -> XCUIElement { app.buttons[label].firstMatch }

    private func exists(_ element: XCUIElement, _ message: String, timeout: TimeInterval = 6) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), message)
    }

    private func gone(_ element: XCUIElement, _ message: String, timeout: TimeInterval = 6) {
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: timeout), .completed, message)
    }

    /// Taps a button (or, failing that, a text) whose label starts with `prefix`.
    private func tapLabel(_ prefix: String, file: StaticString = #filePath, line: UInt = #line) {
        let pred = NSPredicate(format: "label BEGINSWITH %@", prefix)
        let b = app.buttons.matching(pred).firstMatch
        if b.waitForExistence(timeout: 4) { b.tap(); return }
        let t = app.staticTexts.matching(pred).firstMatch
        XCTAssertTrue(t.waitForExistence(timeout: 2), "No control labelled \"\(prefix)\"", file: file, line: line)
        t.tap()
    }

    private func openMenu(forCard index: Int) {
        let more = app.buttons.matching(identifier: "More").element(boundBy: index)
        exists(more, "More button \(index)")
        more.tap()
    }

    // MARK: Home

    func testHomeShowsSeededTimers() {
        exists(button("Tabata"), "Tabata card")
        exists(button("Advanced timer"), "Advanced timer card")
        exists(button("New timer"), "New timer button")
        exists(button("Settings"), "Settings button")
    }

    func testNewSimpleTimerIsSaved() {
        button("New timer").tap()
        tapLabel("Simple timer, Standby")
        exists(app.staticTexts["New timer"], "Editor title")
        button("Save").tap()
        exists(button("Simple timer"), "Saved timer card on Home")
        XCTAssertEqual(app.buttons.matching(identifier: "More").count, 3, "Three cards after saving")
    }

    func testRenameTimer() {
        openMenu(forCard: 1)
        tapLabel("Rename timer")
        let field = app.textFields["Name"]
        exists(field, "Rename field")
        field.tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 30))
        field.typeText("Renamed")
        button("Save").tap()
        exists(button("Renamed"), "Renamed card")
        gone(button("Tabata"), "Old name gone")
    }

    func testDuplicateTimer() {
        openMenu(forCard: 0)
        tapLabel("Duplicate timer")
        let more = app.buttons.matching(identifier: "More")
        let three = XCTNSPredicateExpectation(predicate: NSPredicate(format: "count == 3"), object: more)
        XCTAssertEqual(XCTWaiter().wait(for: [three], timeout: 5), .completed, "Duplicate adds a card")
    }

    func testDeleteTimerAsksForConfirmation() {
        openMenu(forCard: 0)
        tapLabel("Delete timer")
        exists(app.staticTexts["Delete timer?"], "Confirmation dialog")
        button("Delete").tap()
        gone(button("Advanced timer"), "Deleted card gone")
        exists(button("Tabata"), "Other card stays")
    }

    func testDeleteCancelKeepsTimer() {
        openMenu(forCard: 0)
        tapLabel("Delete timer")
        exists(app.staticTexts["Delete timer?"], "Confirmation dialog")
        button("Cancel").tap()
        gone(app.staticTexts["Delete timer?"], "Dialog dismissed")
        exists(button("Advanced timer"), "Card still there")
    }

    func testReorderByDraggingHandle() {
        let tabata = button("Tabata")
        let advanced = button("Advanced timer")
        exists(tabata, "Tabata"); exists(advanced, "Advanced")
        XCTAssertLessThan(advanced.frame.minY, tabata.frame.minY, "Seed order: Advanced first")
        let from = tabata.coordinate(withNormalizedOffset: CGVector(dx: 0.07, dy: 0.5))
        let to = advanced.coordinate(withNormalizedOffset: CGVector(dx: 0.07, dy: 0.1))
        from.press(forDuration: 0.5, thenDragTo: to)
        let moved = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in tabata.frame.minY < advanced.frame.minY }, object: nil
        )
        XCTAssertEqual(XCTWaiter().wait(for: [moved], timeout: 5), .completed, "Tabata should now be first")
    }

    // MARK: Run

    func testRunStartsCountsDownAndPauses() {
        button("Tabata").tap()
        exists(button("Start"), "Start button")
        let clock = app.staticTexts.matching(NSPredicate(format: "label MATCHES %@", "\\d\\d:\\d\\d")).firstMatch
        exists(clock, "Clock")
        let first = clock.label
        button("Start").tap()
        exists(button("Pause"), "Pause button after Start")
        let changed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in clock.label != first }, object: nil)
        XCTAssertEqual(XCTWaiter().wait(for: [changed], timeout: 6), .completed, "Clock should count down")
        button("Pause").tap()
        exists(button("Resume"), "Resume button after Pause")
        button("Close").tap()
        exists(button("New timer"), "Back on Home after Close")
    }

    func testRunResetReturnsToStart() {
        button("Tabata").tap()
        let clock = app.staticTexts.matching(NSPredicate(format: "label MATCHES %@", "\\d\\d:\\d\\d")).firstMatch
        exists(clock, "Clock")
        let first = clock.label
        button("Start").tap()
        exists(button("Pause"), "Pause button")
        sleep(3)
        button("Reset").tap()
        exists(button("Start"), "Start button after Reset")
        XCTAssertEqual(clock.label, first, "Reset restores the first phase time")
    }

    // MARK: Editor

    func testSimpleEditorRoundsStepperUpdatesTotal() {
        openMenu(forCard: 1)
        tapLabel("Edit timer")
        let total = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Total'")).firstMatch
        exists(total, "Total line")
        let before = total.label
        button("Increase").tap()
        let changed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in total.label != before }, object: nil)
        XCTAssertEqual(XCTWaiter().wait(for: [changed], timeout: 4), .completed, "Total changes (was \(before))")
    }

    func testPhaseDurationCanBeTyped() {
        openMenu(forCard: 1)
        tapLabel("Edit timer")
        button("10s").tap()
        let field = app.textFields["Or type total seconds"]
        exists(field, "Seconds field")
        field.tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 8))
        field.typeText("45")
        button("Set").tap()
        exists(button("45s"), "Phase now 45s")
    }

    func testAddAndRemovePhase() {
        openMenu(forCard: 1)
        tapLabel("Edit timer")
        let remove = app.buttons.matching(identifier: "Remove phase")
        exists(remove.firstMatch, "Phase rows")
        let n = remove.count
        let chips = app.buttons.matching(identifier: "Work")
        chips.element(boundBy: chips.count - 1).tap()
        let added = XCTNSPredicateExpectation(predicate: NSPredicate(format: "count == %d", n + 1), object: remove)
        XCTAssertEqual(XCTWaiter().wait(for: [added], timeout: 4), .completed, "Phase added")
        remove.element(boundBy: 0).tap()
        let removed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "count == %d", n), object: remove)
        XCTAssertEqual(XCTWaiter().wait(for: [removed], timeout: 4), .completed, "Phase removed")
    }

    func testAdvancedEditorDuplicateAndDeleteRound() {
        button("New timer").tap()
        tapLabel("Advanced timer, Rounds")
        // A new advanced timer starts with three rounds.
        exists(button("Round 3"), "Round 3 exists")
        XCTAssertFalse(button("Round 4").exists, "No Round 4 yet")
        button("Duplicate round").tap()
        exists(button("Round 4"), "Round 4 after duplicate")
        app.buttons.matching(identifier: "Delete round").element(boundBy: 3).tap()
        gone(button("Round 4"), "Round 4 gone after delete")
    }

    func testEditorBackDiscardsNewTimer() {
        button("New timer").tap()
        tapLabel("Simple timer, Standby")
        button("Back").tap()
        exists(button("New timer"), "Home")
        XCTAssertEqual(app.buttons.matching(identifier: "More").count, 2, "No timer was added")
    }

    // MARK: Diagnostics (writes files for CI to upload; always passes)

    func testDiagnosticMenuTap() {
        let dir = "/tmp/timeit-uitests"
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        func dump(_ name: String) {
            try? app.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(dir)/diag-\(name).png"))
            try? app.debugDescription.write(toFile: "\(dir)/diag-\(name).txt", atomically: true, encoding: .utf8)
        }
        let more = app.buttons.matching(identifier: "More").element(boundBy: 0)
        exists(more, "More")
        more.tap()
        sleep(2)
        dump("1-menu-open")
        let items = app.buttons.matching(NSPredicate(format: "label == 'Delete timer'")).allElementsBoundByIndex
        var report = "Delete timer buttons: \(items.count)\n"
        for (i, e) in items.enumerated() { report += "  [\(i)] frame \(e.frame) hittable \(e.isHittable)\n" }
        try? report.write(toFile: "\(dir)/diag-items.txt", atomically: true, encoding: .utf8)
        if let first = items.last { first.tap() }
        sleep(2)
        dump("2-after-tap")
    }

    // MARK: Settings

    func testThemeSwitchChangesSelection() {
        button("Settings").tap()
        exists(button("Light"), "Light segment")
        button("Light").tap()
        let selected = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in (self.button("Light").value as? String) == "Selected" }, object: nil
        )
        XCTAssertEqual(XCTWaiter().wait(for: [selected], timeout: 4), .completed, "Light selected")
    }

    func testDeleteWithoutConfirmationSkipsDialog() {
        button("Settings").tap()
        tapLabel("Delete without confirmation")
        button("Back").tap()
        openMenu(forCard: 0)
        tapLabel("Delete timer")
        gone(button("Advanced timer"), "Deleted immediately")
        XCTAssertFalse(app.staticTexts["Delete timer?"].exists, "No confirmation dialog")
    }

    func testGuideOpensFromSettings() {
        button("Settings").tap()
        tapLabel("User guide")
        exists(button("Back"), "Guide back button")
        button("Back").tap()
        exists(button("User guide"), "Back on Settings")
    }
}
