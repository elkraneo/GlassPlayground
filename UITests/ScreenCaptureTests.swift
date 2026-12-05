import XCTest

/// Captures each screen on a device so its claims can be checked by eye:
/// `xcodebuild test -scheme GlassPlayground -destination 'id=<UDID>'`, then
/// `xcrun xcresulttool export attachments --path <result>.xcresult --output-path <folder>`.
@MainActor
final class ScreenCaptureTests: XCTestCase {
    private let screens = [
        "morph", "spacing", "union", "variants", "controls", "concentric",
        "toolbar", "presentations", "bars", "backgroundExtension", "tabBar",
        "layering", "clearOverMedia", "accessibility", "uikit",
    ]

    override func setUp() { continueAfterFailure = true }

    func testEveryScreen() {
        for screen in screens {
            let app = launch(screen)
            capture("\(screen)-0")
            app.swipeUp(velocity: .slow)
            capture("\(screen)-1")
            app.terminate()
        }
    }

    /// The two lists under their bars: at rest, after a small scroll of each, and after a long one.
    func testBarsWhileScrolling() {
        let app = launch("bars")
        capture("bars-rest")
        for y in [0.45, 0.85] {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y - 0.04)))
        }
        capture("bars-small-scroll")
        for y in [0.45, 0.85] {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y - 0.12)))
        }
        capture("bars-long-scroll")
        app.segmentedControls.buttons["Hard"].firstMatch.tap()
        capture("bars-hard-edge")
        app.terminate()
    }

    /// Where circles in a container start to fuse: distance and container spacing, as fractions of each slider.
    func testMergeDistances() {
        let app = launch("spacing")
        for (distance, spacing) in [(0.5, 0.5), (0.25, 0.5), (0.1, 0.5), (0.0, 0.5), (0.25, 0.0), (0.25, 1.0), (0.5, 1.0)] {
            app.sliders["distance"].firstMatch.adjust(toNormalizedSliderPosition: distance)
            app.sliders["spacing"].firstMatch.adjust(toNormalizedSliderPosition: spacing)
            capture("merge-d\(Int(distance * 60))-s\(Int(spacing * 80))")
        }
        app.terminate()
    }

    /// The morph in slow motion, one frame every 0.4 s.
    func testMorphFrames() {
        let app = launch("morph")
        app.buttons["Expand"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Collapse"].firstMatch.waitForExistence(timeout: 5), "the cluster did not expand")
        for frame in 0..<6 {
            capture("morph-\(frame)")
            Thread.sleep(forTimeInterval: 0.4)
        }
        app.terminate()
    }

    private func launch(_ screen: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-demo", screen]
        app.launch()
        XCTAssertTrue(app.descendants(matching: .any)["screen-\(screen)"].firstMatch.waitForExistence(timeout: 5),
                      "\(screen) did not open")
        Thread.sleep(forTimeInterval: 1)
        return app
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
