// SPDX-License-Identifier: GPL-3.0-or-later

import AppIntents
import XCTest
@testable import Origami

final class OrigamiIntentTests: XCTestCase {
    func testNoIntentBringsTheAppToTheFront() {
        XCTAssertFalse(PauseOrigamiIntent.openAppWhenRun)
        XCTAssertFalse(ResumeOrigamiIntent.openAppWhenRun)
        XCTAssertFalse(ToggleOrigamiIntent.openAppWhenRun)
        XCTAssertFalse(GetOrigamiStatusIntent.openAppWhenRun)
    }

    func testEveryStatusHasAName() {
        for status in OrigamiStatus.allCases {
            XCTAssertNotNil(OrigamiStatus.caseDisplayRepresentations[status], "\(status)")
        }
    }

    func testTheFourActionsAreOfferedAsShortcuts() {
        XCTAssertEqual(OrigamiShortcuts.appShortcuts.count, 4)
    }
}
