// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import SwiftUI

/// Owns the onboarding window. First run shows practice, permission and
/// ready; reopening from the menu shows the practice step again (followed by
/// the permission step only if access is still missing).
final class OnboardingWindowController: NSObject, NSWindowDelegate {
    private let env: UIEnvironment
    private var window: OrigamiWindow?
    private var model: OnboardingModel?
    private var homeFrame: NSRect?

    init(env: UIEnvironment) {
        self.env = env
        super.init()
    }

    var isVisible: Bool {
        window?.isVisible ?? false
    }

    func show() {
        if let existing = self.window, existing.isVisible {
            NSApp.activate(ignoringOtherApps: true)
            existing.makeKeyAndOrderFront(nil)
            return
        }

        let newModel = OnboardingModel(env: env)
        let wasFirstRun = newModel.isFirstRun
        newModel.onWaitingChanged = { [weak self] waiting in
            self?.setWaiting(waiting)
        }
        newModel.onFinish = { [weak self] openSettings in
            self?.finish(openSettings: openSettings, firstRun: wasFirstRun)
        }

        let hosting = NSHostingController(rootView: OnboardingView(model: newModel, settings: env.settings))
        let newWindow = OrigamiWindow(
            contentRect: NSRect(x: 0, y: 0, width: 520, height: 420),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        newWindow.contentViewController = hosting
        newWindow.setContentSize(NSSize(width: 520, height: 420))
        newWindow.title = String(localized: "Welcome to Origami")
        newWindow.titleVisibility = .hidden
        newWindow.titlebarAppearsTransparent = true
        newWindow.isMovableByWindowBackground = false
        newWindow.standardWindowButton(.miniaturizeButton)?.isHidden = true
        newWindow.standardWindowButton(.zoomButton)?.isHidden = true
        newWindow.isReleasedWhenClosed = false
        newWindow.delegate = self
        newWindow.alphaValue = 1
        newWindow.center()

        self.model = newModel
        self.window = newWindow
        self.homeFrame = nil

        newModel.start()
        NSApp.activate(ignoringOtherApps: true)
        newWindow.makeKeyAndOrderFront(nil)
    }

    func close() {
        window?.close()
    }

    // MARK: NSWindowDelegate

    func windowWillClose(_ notification: Notification) {
        model?.teardown()
        model = nil
        if let window {
            window.level = .normal
            window.delegate = nil
            // Drop the SwiftUI tree so nothing keeps observing.
            window.contentViewController = nil
        }
        window = nil
        homeFrame = nil
    }

    // MARK: Private

    /// While waiting for the switch to be flipped, sit in the left third of
    /// the screen, above System Settings, so both are visible at once.
    private func setWaiting(_ waiting: Bool) {
        guard let window else { return }
        let animate = !OrigamiMotion.systemReduceMotion
        if waiting {
            homeFrame = window.frame
            window.level = .floating
            guard let visible = (window.screen ?? NSScreen.main)?.visibleFrame else { return }
            var frame = window.frame
            let third = visible.width / 3
            frame.origin.x = max(visible.minX + 16, visible.minX + (third - frame.width) / 2)
            frame.origin.y = visible.midY - frame.height / 2
            window.setFrame(frame, display: true, animate: animate)
        } else {
            window.level = .normal
            if let homeFrame {
                window.setFrame(homeFrame, display: true, animate: animate)
            }
            homeFrame = nil
            NSApp.activate(ignoringOtherApps: true)
            window.makeKeyAndOrderFront(nil)
        }
    }

    private func finish(openSettings: Bool, firstRun: Bool) {
        let complete: () -> Void = { [weak self] in
            guard let self else { return }
            let closing = self.window
            self.close()
            closing?.alphaValue = 1
            if openSettings {
                self.env.actions.showSettings()
            }
            if firstRun {
                NotificationCenter.default.post(name: .origamiOnboardingFinished, object: nil)
            }
        }

        guard let window, window.isVisible else {
            complete()
            return
        }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            window.animator().alphaValue = 0
        }, completionHandler: complete)
    }
}
