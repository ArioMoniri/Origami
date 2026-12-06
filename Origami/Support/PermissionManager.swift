// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import ApplicationServices
import Combine

/// Tracks the one permission Origami needs: Accessibility, which is what lets
/// it move and resize windows that belong to other apps.
///
/// macOS does not allow an app to grant itself this permission, and there is
/// no in-app switch that can stand in for the one in System Settings. What
/// this class does instead is make that single trip as short as possible:
///
///  * `request()` asks macOS to list Origami under Privacy & Security ›
///    Accessibility and takes the user straight to that pane, so the only
///    thing left to do is flip one switch.
///  * The grant is detected while the app keeps running. No relaunch, and no
///    second prompt: the UI simply moves on.
///  * Nothing here is ever called on a timer to nag. The system prompt is
///    shown at most once per launch and only in response to a click.
final class PermissionManager: ObservableObject {
    @Published private(set) var isTrusted: Bool

    private var pollTimer: Timer?
    private var observer: NSObjectProtocol?
    private var hasShownSystemPrompt = false

    /// Injected so tests can drive the state without touching TCC.
    private let trustCheck: () -> Bool

    init(trustCheck: @escaping () -> Bool = { AXIsProcessTrusted() }) {
        self.trustCheck = trustCheck
        self.isTrusted = trustCheck()
    }

    deinit {
        stopMonitoring()
    }

    /// Keeps `isTrusted` current. Safe to call more than once.
    func startMonitoring() {
        guard observer == nil else { return }
        // Posted system-wide whenever any app's Accessibility trust changes.
        observer = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("com.apple.accessibility.api"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            // TCC updates a moment after the notification is posted.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { self?.refresh() }
        }
        // The notification is not documented, so also poll, cheaply. The
        // check is a local call that does not wake any other process.
        let timer = Timer(timeInterval: 1.0, repeats: true) { [weak self] _ in self?.refresh() }
        timer.tolerance = 0.3
        RunLoop.main.add(timer, forMode: .common)
        pollTimer = timer
        refresh()
    }

    func stopMonitoring() {
        pollTimer?.invalidate()
        pollTimer = nil
        if let observer {
            DistributedNotificationCenter.default().removeObserver(observer)
        }
        observer = nil
    }

    func refresh() {
        let now = trustCheck()
        if now != isTrusted { isTrusted = now }
    }

    /// The single "grant access" action behind the button in onboarding and
    /// in the menu. Call only in response to a user click.
    func request() {
        refresh()
        guard !isTrusted else { return }
        #if APPSTORE
        // Sandboxed apps cannot raise the system prompt; go straight to the pane.
        openSystemSettings()
        #else
        if !hasShownSystemPrompt {
            hasShownSystemPrompt = true
            // Registers Origami in the Accessibility list and shows the
            // system's own sheet, whose button opens the right pane.
            let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
            _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
        } else {
            // The system sheet only appears once per launch. A second click
            // means the user dismissed it, so take them there directly.
            openSystemSettings()
        }
        #endif
    }

    /// Opens System Settings › Privacy & Security › Accessibility.
    func openSystemSettings() {
        let candidates = [
            "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility",
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility",
        ]
        for string in candidates {
            if let url = URL(string: string), NSWorkspace.shared.open(url) { return }
        }
    }
}
