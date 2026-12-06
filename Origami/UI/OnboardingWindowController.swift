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
        // The window is sized here, not by SwiftUI: left to itself the hosting
        // controller adds the title bar's height to the content's and leaves
        // an empty band under the view.
        hosting.sizingOptions = []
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

    /// While waiting for the switch to be flipped, float beside System
    /// Settings so both are visible at once.
    private func setWaiting(_ waiting: Bool) {
        guard let window else { return }
        let animate = !OrigamiMotion.systemReduceMotion
        if waiting {
            homeFrame = window.frame
            window.level = .floating
            moveAside(animated: animate)
            // System Settings takes a moment to open, and may open anywhere.
            // Look again once it has, and step out of its way.
            for delay in [0.8, 2.0, 4.0] {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                    guard let self, self.homeFrame != nil else { return }
                    self.moveAside(animated: animate)
                }
            }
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

    /// Puts the window next to System Settings when it is open, otherwise in
    /// the left third of the screen.
    private func moveAside(animated: Bool) {
        guard let window else { return }
        guard let visible = (window.screen ?? NSScreen.main)?.visibleFrame else { return }
        var frame = window.frame
        let gap: CGFloat = 12
        let margin: CGFloat = 16
        let leftEdge = visible.minX + margin
        let rightEdge = visible.maxX - frame.width - margin

        if let settings = OnboardingWindowController.systemSettingsFrame(), settings.intersects(visible) {
            let right = settings.maxX + gap
            let left = settings.minX - gap - frame.width
            if right <= rightEdge {
                frame.origin.x = right
            } else if left >= leftEdge {
                frame.origin.x = left
            } else {
                // No room on either side: take the edge that hides less.
                let roomRight = visible.maxX - settings.maxX
                let roomLeft = settings.minX - visible.minX
                frame.origin.x = roomRight >= roomLeft ? rightEdge : leftEdge
            }
            let centred = settings.midY - frame.height / 2
            frame.origin.y = min(max(centred, visible.minY + margin), visible.maxY - frame.height - margin)
        } else {
            let third = visible.width / 3
            frame.origin.x = max(leftEdge, visible.minX + (third - frame.width) / 2)
            frame.origin.y = visible.midY - frame.height / 2
        }

        guard frame != window.frame else { return }
        window.setFrame(frame, display: true, animate: animated)
    }

    /// The frame of the System Settings window, in AppKit screen
    /// coordinates. Window bounds and owners are readable without any
    /// permission.
    private static func systemSettingsFrame() -> NSRect? {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]],
              let primary = NSScreen.screens.first else { return nil }
        var best: NSRect?
        for entry in list {
            guard (entry[kCGWindowLayer as String] as? Int) == 0,
                  let pid = entry[kCGWindowOwnerPID as String] as? pid_t,
                  NSRunningApplication(processIdentifier: pid)?.bundleIdentifier == "com.apple.systempreferences",
                  let boundsValue = entry[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: boundsValue as CFDictionary),
                  bounds.width > 200, bounds.height > 200 else { continue }
            // Core Graphics measures from the top of the primary display.
            let rect = NSRect(x: bounds.minX,
                              y: primary.frame.maxY - bounds.maxY,
                              width: bounds.width,
                              height: bounds.height)
            if best == nil || rect.width * rect.height > best!.width * best!.height {
                best = rect
            }
        }
        return best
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
