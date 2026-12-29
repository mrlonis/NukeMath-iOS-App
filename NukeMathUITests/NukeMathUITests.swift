//
//  NukeMathUITests.swift
//  NukeMathUITests
//
//  Created by Matthew Lonis on 12/15/26.
//

import Testing
import XCUIAutomation

// Serialized, and each test terminates its app before the next one launches: otherwise the
// first test's cleanup can end the app the second test just launched. The shared scheme turns off
// automatic screen capture, which otherwise breaks tests that run longer than 30 seconds (see AGENTS.md).
@MainActor
@Suite(.serialized)
struct NukeMathUITests {
    /// Generous, because a slow CI runner can take several seconds for one query. A wait ends as soon as
    /// its condition holds, so this costs nothing when the tests pass.
    private let timeout: TimeInterval = 30

    @Test func firstLaunchSetupThenConvert() throws {
        let app = try launchFreshAndSave950Watts()
        defer { app.terminate() }

        // The box says 4:00 at 1100 W.
        app.buttons["boxWatts-1100"].tap()
        setBoxTime(in: app, minutes: "4 minutes", seconds: "0 seconds")

        // The card shows 4:38. XCUITest only sees accessibility text, which reads it in words.
        #expect(result(in: app).wait(for: \.label, toEqual: "Cook for 4 minutes 38 seconds", timeout: timeout))
    }

    @Test func otherBoxWattage() throws {
        let app = try launchFreshAndSave950Watts()
        defer { app.terminate() }

        // Other starts from the selected chip, 1100 W. Five steps down is 850 W.
        app.buttons["boxWatts-other"].tap()
        let save = app.buttons["otherWattageSaveButton"]
        try #require(save.waitForExistence(timeout: timeout), "Other should open the wattage sheet")
        let decrement = app.buttons["otherWattageStepper-Decrement"]
        for _ in 0..<5 { decrement.tap() }
        save.tap()
        try #require(save.waitForNonExistence(timeout: timeout), "Save should dismiss the sheet")
        #expect(app.buttons["boxWatts-other"].wait(for: \.label, toEqual: "Other wattage, 850 watts", timeout: timeout))

        // 4:00 at 850 W on a 950 W microwave is 3:35.
        setBoxTime(in: app, minutes: "4 minutes", seconds: "0 seconds")
        #expect(result(in: app).wait(for: \.label, toEqual: "Cook for 3 minutes 35 seconds", timeout: timeout))
    }

    @Test func boxWattageAndTimeSurviveRelaunch() throws {
        let app = try launchFreshAndSave950Watts()
        defer { app.terminate() }

        // A fresh install starts at 4:00 and 1100 W, which is 4:38 at 950 W.
        #expect(result(in: app).wait(for: \.label, toEqual: "Cook for 4 minutes 38 seconds", timeout: timeout))

        // 2:30 at 800 W is 2:06 at 950 W. Every value differs from its default.
        app.buttons["boxWatts-800"].tap()
        setBoxTime(in: app, minutes: "2 minutes", seconds: "30 seconds")
        try #require(result(in: app).wait(for: \.label, toEqual: "Cook for 2 minutes 6 seconds", timeout: timeout))

        // Relaunch without --reset-settings, so the app starts from what it saved.
        app.terminate()
        app.launchArguments = []
        app.launch()

        #expect(result(in: app).wait(for: \.label, toEqual: "Cook for 2 minutes 6 seconds", timeout: timeout))
        #expect(app.buttons["wattageButton"].label == "Microwave wattage, 950 watts")
        #expect(app.buttons["boxWatts-800"].isSelected)
        #expect(app.pickers["boxMinutes"].pickerWheels.firstMatch.value as? String == "2 minutes")
        #expect(app.pickers["boxSeconds"].pickerWheels.firstMatch.value as? String == "30 seconds")
    }

    // The time wheels are magnified at large text sizes, so check they still take touches and convert.
    @Test func setBoxTimeAtLargestTextSize() throws {
        let app = try launchFreshAndSave950Watts(
            extraArguments: ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        )
        defer { app.terminate() }

        // The wheels start below the fold at this size.
        app.swipeUp()
        setBoxTime(in: app, minutes: "2 minutes", seconds: "30 seconds")

        // 2:30 at 1100 W is 2:54 at 950 W.
        #expect(result(in: app).wait(for: \.label, toEqual: "Cook for 2 minutes 54 seconds", timeout: timeout))
    }

    @Test func whyConvertOpensFromInfoButtonAndFootnote() throws {
        let app = try launchFreshAndSave950Watts()
        defer { app.terminate() }
        let done = app.buttons["whyConvertDoneButton"]

        app.buttons["whyConvertButton"].tap()
        try #require(done.waitForExistence(timeout: timeout), "The info button should open the Why Convert sheet")
        done.tap()
        try #require(done.waitForNonExistence(timeout: timeout), "Done should dismiss the Why Convert sheet")

        // The footnote can be below the fold on smaller phones. The tap scrolls it into view.
        app.buttons["whyConvertFootnote"].tap()
        try #require(done.waitForExistence(timeout: timeout), "The footnote should open the Why Convert sheet")
        done.tap()
        #expect(done.waitForNonExistence(timeout: timeout))
    }

    // Doesn't tap the links, because that would leave the app and load the pages in Safari.
    @Test func settingsShowsSupportAndPrivacyLinks() throws {
        let app = try launchFreshAndSave950Watts()
        defer { app.terminate() }

        app.buttons["wattageButton"].tap()
        let links = app.descendants(matching: .any)
        #expect(links["supportLink"].firstMatch.waitForExistence(timeout: timeout))
        #expect(links["privacyPolicyLink"].firstMatch.waitForExistence(timeout: timeout))
    }

    /// Launches like a fresh install, then sets the microwave to 950 W in the first-launch sheet.
    private func launchFreshAndSave950Watts(extraArguments: [String] = []) throws -> XCUIApplication {
        let app = XCUIApplication()
        // Start with no saved wattage. NukeMathApp handles this argument.
        app.launchArguments = ["--reset-settings"] + extraArguments
        app.launch()

        // First launch asks for the microwave's wattage. The stepper starts at 1000 W.
        let save = app.buttons["saveButton"]
        let decrement = app.buttons["wattageStepper-Decrement"]
        try #require(save.waitForExistence(timeout: timeout), "Settings sheet should open on first launch")
        // On a slow CI runner, the accessibility tree can list the stepper without its buttons if it is read while
        // the sheet is still loading. It then stays that way, so waiting doesn't help, but a relaunch does.
        for _ in 0..<2 where !decrement.waitForExistence(timeout: 10) {
            app.terminate()
            app.launch()
            try #require(save.waitForExistence(timeout: timeout), "Settings sheet should open on first launch")
        }
        decrement.tap()
        save.tap()
        try #require(save.waitForNonExistence(timeout: timeout), "Save should dismiss the settings sheet")
        #expect(app.buttons["wattageButton"].wait(for: \.label, toEqual: "Microwave wattage, 950 watts", timeout: timeout))
        return app
    }

    private func setBoxTime(in app: XCUIApplication, minutes: String, seconds: String) {
        app.pickers["boxMinutes"].pickerWheels.firstMatch.adjust(toPickerWheelValue: minutes)
        app.pickers["boxSeconds"].pickerWheels.firstMatch.adjust(toPickerWheelValue: seconds)
    }

    private func result(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["result"]
    }
}
