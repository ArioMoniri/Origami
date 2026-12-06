// SPDX-License-Identifier: GPL-3.0-or-later

import XCTest
@testable import Origami

final class PermissionFlowTests: XCTestCase {
    private func version(_ major: Int, _ minor: Int = 0, _ patch: Int = 0) -> OperatingSystemVersion {
        OperatingSystemVersion(majorVersion: major, minorVersion: minor, patchVersion: patch)
    }

    func testEveryReleaseBefore27Point3KeepsTheSystemPrompt() {
        for candidate in [version(13), version(13, 6, 9), version(14, 5), version(15, 7, 2),
                          version(26), version(26, 5), version(27), version(27, 0, 1), version(27, 2, 9)] {
            XCTAssertEqual(PermissionFlow.flow(for: candidate), .systemPrompt,
                           "\(candidate.majorVersion).\(candidate.minorVersion).\(candidate.patchVersion)")
        }
    }

    func testFrom27Point3TheStepsAreManual() {
        for candidate in [version(27, 3), version(27, 3, 1), version(27, 4), version(27, 10),
                          version(28), version(28, 0, 1), version(30, 1)] {
            XCTAssertEqual(PermissionFlow.flow(for: candidate), .manualSteps,
                           "\(candidate.majorVersion).\(candidate.minorVersion).\(candidate.patchVersion)")
        }
    }

    func testOverrideForcesEitherFlow() {
        XCTAssertEqual(PermissionFlow.flow(for: version(14), override: "manualSteps"), .manualSteps)
        XCTAssertEqual(PermissionFlow.flow(for: version(28), override: "systemPrompt"), .systemPrompt)
    }

    func testUnknownOverrideIsIgnored() {
        XCTAssertEqual(PermissionFlow.flow(for: version(14), override: "nonsense"), .systemPrompt)
        XCTAssertEqual(PermissionFlow.flow(for: version(27, 3), override: ""), .manualSteps)
        XCTAssertEqual(PermissionFlow.flow(for: version(27, 3), override: nil), .manualSteps)
    }
}

final class PermissionManagerRequestTests: XCTestCase {
    private var prompts = 0
    private var opened: [URL] = []
    private var revealed: [URL] = []
    private var trusted = false
    private var acceptsLinks = true

    override func setUp() {
        super.setUp()
        prompts = 0
        opened = []
        revealed = []
        trusted = false
        acceptsLinks = true
    }

    private func manager(_ flow: PermissionFlow) -> PermissionManager {
        let actions = PermissionManager.SystemActions(
            promptForTrust: { [unowned self] in self.prompts += 1 },
            open: { [unowned self] url in
                self.opened.append(url)
                return self.acceptsLinks
            },
            reveal: { [unowned self] url in self.revealed.append(url) })
        return PermissionManager(trustCheck: { [unowned self] in self.trusted }, flow: flow, actions: actions)
    }

    func testSystemPromptFlowIsUnchanged() {
        let manager = manager(.systemPrompt)
        XCTAssertEqual(manager.flow, .systemPrompt)

        // First click: the system's own sheet, which leads to the pane.
        manager.request()
        XCTAssertEqual(prompts, 1)
        XCTAssertTrue(opened.isEmpty)

        // Second click: the sheet only shows once, so open the pane.
        manager.request()
        XCTAssertEqual(prompts, 1)
        XCTAssertEqual(opened.count, 1)
        XCTAssertEqual(opened.first?.absoluteString,
                       "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    }

    func testManualFlowRegistersOnceAndOpensSettingsEveryTime() {
        let manager = manager(.manualSteps)

        manager.request()
        XCTAssertEqual(prompts, 1, "Still asked once, so Origami is listed as recently requested")
        XCTAssertEqual(opened.count, 1, "No system sheet to lead the way, so Settings opens at once")

        manager.request()
        manager.request()
        XCTAssertEqual(prompts, 1)
        XCTAssertEqual(opened.count, 3)
    }

    func testNothingHappensOnceAccessIsGranted() {
        for flow in [PermissionFlow.systemPrompt, .manualSteps] {
            let manager = manager(flow)
            trusted = true
            manager.request()
            XCTAssertTrue(manager.isTrusted)
            XCTAssertEqual(prompts, 0)
            XCTAssertTrue(opened.isEmpty)
        }
    }

    func testSecondLinkIsTriedWhenTheFirstIsRefused() {
        acceptsLinks = false
        let manager = manager(.manualSteps)
        manager.openSystemSettings()
        XCTAssertEqual(opened.count, 2)
        XCTAssertNotEqual(opened[0], opened[1])
    }

    func testRevealShowsTheAppItself() {
        let manager = manager(.manualSteps)
        manager.revealInFinder()
        XCTAssertEqual(revealed, [Bundle.main.bundleURL])
    }

    func testGrantIsNoticedInBothFlows() {
        for flow in [PermissionFlow.systemPrompt, .manualSteps] {
            trusted = false
            let manager = manager(flow)
            XCTAssertFalse(manager.isTrusted)
            trusted = true
            manager.refresh()
            XCTAssertTrue(manager.isTrusted, "\(flow)")
        }
    }
}
