// SPDX-License-Identifier: GPL-3.0-or-later

import XCTest
@testable import Origami

final class MultitouchLayoutTests: XCTestCase {
    /// The private touch struct must be 96 bytes on both architectures, or
    /// every field after the first would be read from the wrong place.
    func testTouchStructLayout() {
        XCTAssertEqual(MultitouchLayout.touchSize, 96)
        XCTAssertEqual(MultitouchLayout.touchStride, 96)
    }

    func testOnlyFingersOnTheGlassCount() {
        // 3 make-touch and 4 touching; not hovering (2), lifting (5) or
        // lingering (6).
        XCTAssertEqual(Array(MultitouchLayout.touchingStates), [3, 4])
    }
}

final class SyntheticTouchSourceTests: XCTestCase {
    func testDemoScriptStaysWithinWhatTheEngineAccepts() {
        var engine = GestureEngine()
        let limit = engine.configuration.maximumNormalizedStep
        var previous: [TouchPoint] = []
        var moved = false
        var resized = false
        var time: TimeInterval = 0
        for step in SyntheticTouchSource.demoScript {
            let frames = max(1, Int(step.duration * 90))
            for index in 0..<frames {
                let touches = step.touches(Double(index) / Double(frames))
                XCTAssertLessThanOrEqual(touches.count, 2)
                for touch in touches {
                    XCTAssertTrue((0...1).contains(touch.position.x) && (0...1).contains(touch.position.y))
                    if let before = previous.first(where: { $0.id == touch.id }) {
                        XCTAssertLessThan(abs(touch.position.x - before.position.x), limit)
                        XCTAssertLessThan(abs(touch.position.y - before.position.y), limit)
                    }
                }
                if let update = engine.process(TouchFrame(timestamp: time, touches: touches)) {
                    if update.kind == .move { moved = true }
                    if update.kind == .resize { resized = true }
                }
                previous = touches
                time += 1.0 / 90
            }
        }
        XCTAssertTrue(moved, "The demo shows a move")
        XCTAssertTrue(resized, "The demo shows a resize")
    }

    func testPlaysTheScriptAndFramesItWithArmAndDisarm() {
        let script = [
            SyntheticTouchSource.Step(duration: 0.05) { _ in
                [TouchPoint(id: 1, position: CGPoint(x: 0.5, y: 0.5))]
            },
        ]
        let source = SyntheticTouchSource(script: script, frameRate: 200)
        let lock = NSLock()
        var events: [String] = []
        let finished = expectation(description: "script finished")
        source.onFrame = { frame in
            lock.lock()
            events.append(frame.touches.isEmpty ? "up" : "touch")
            lock.unlock()
        }
        source.onArmedChange = { armed in
            lock.lock()
            events.append(armed ? "arm" : "disarm")
            lock.unlock()
            if !armed { finished.fulfill() }
        }
        source.start()
        wait(for: [finished], timeout: 5)

        lock.lock()
        let seen = events
        lock.unlock()
        XCTAssertEqual(seen.first, "arm")
        XCTAssertEqual(Array(seen.suffix(2)), ["up", "disarm"], "Fingers lift before the keys do")
        XCTAssertTrue(seen.contains("touch"))
    }
}

final class UpdaterConfigurationTests: XCTestCase {
    private let key = String(repeating: "A", count: 43) + "="

    func testConfiguredBuild() {
        XCTAssertTrue(UpdaterController.isConfigured([
            "SUFeedURL": "https://example.com/appcast.xml",
            "SUPublicEDKey": key,
        ]))
    }

    func testMissingOrEmptyValuesDisableUpdates() {
        XCTAssertFalse(UpdaterController.isConfigured(nil))
        XCTAssertFalse(UpdaterController.isConfigured([:]))
        XCTAssertFalse(UpdaterController.isConfigured(["SUFeedURL": "https://example.com/appcast.xml"]))
        XCTAssertFalse(UpdaterController.isConfigured(["SUFeedURL": "", "SUPublicEDKey": key]))
        XCTAssertFalse(UpdaterController.isConfigured(["SUFeedURL": "https://example.com/a.xml", "SUPublicEDKey": "  "]))
    }

    func testUnexpandedBuildSettingsCountAsMissing() {
        XCTAssertFalse(UpdaterController.isConfigured([
            "SUFeedURL": "$(ORIGAMI_APPCAST_URL)",
            "SUPublicEDKey": "$(ORIGAMI_SPARKLE_PUBLIC_KEY)",
        ]))
    }

    func testFeedMustBeHTTPS() {
        XCTAssertFalse(UpdaterController.isConfigured([
            "SUFeedURL": "http://example.com/appcast.xml",
            "SUPublicEDKey": key,
        ]))
        XCTAssertFalse(UpdaterController.isConfigured(["SUFeedURL": "not a url", "SUPublicEDKey": key]))
    }
}
