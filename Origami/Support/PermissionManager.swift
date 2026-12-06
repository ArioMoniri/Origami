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
///
/// From macOS 27.3 the system no longer does its half of this (see
/// `PermissionFlow`). The calls made are the same, plus opening System
/// Settings straight away, and the UI shows the steps the user has to take.
///
/// A grant may also be narrower than it used to be: macOS 27.3 can allow
/// Origami to control some apps and not others. That needs nothing here.
/// `isTrusted` is the global answer; an app Origami may not control simply
/// yields no window under the pointer (`AXWindow.window(at:)` returns `nil`
/// when its calls are refused), so the gesture does nothing there and works
/// everywhere else. UNVERIFIED on 27.3 itself.
final class PermissionManager: ObservableObject {
    /// The calls into the system, gathered so tests can replace them.
    struct SystemActions {
        /// Asks macOS to register Origami and, where it still does, to show
        /// its sheet.
        var promptForTrust: () -> Void
        /// Opens a System Settings link. Returns whether it was accepted.
        var open: (URL) -> Bool
        /// Shows a file in Finder, selected.
        var reveal: (URL) -> Void

        static let live = SystemActions(
            promptForTrust: {
                let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
                _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
            },
            open: { NSWorkspace.shared.open($0) },
            reveal: { NSWorkspace.shared.activateFileViewerSelecting([$0]) })
    }

    @Published private(set) var isTrusted: Bool
    /// Which set of instructions applies on this Mac.
    let flow: PermissionFlow

    private var pollTimer: Timer?
    private var observer: NSObjectProtocol?
    private var hasShownSystemPrompt = false

    /// Injected so tests can drive the state without touching TCC.
    private let trustCheck: () -> Bool
    private let actions: SystemActions

    init(trustCheck: @escaping () -> Bool = { AXIsProcessTrusted() },
         flow: PermissionFlow = .current,
         actions: SystemActions = .live) {
        self.trustCheck = trustCheck
        self.flow = flow
        self.actions = actions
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
        if !hasShownSystemPrompt {
            hasShownSystemPrompt = true
            // Registers Origami in the Accessibility list and shows the
            // system's own sheet, whose button opens the right pane.
            actions.promptForTrust()
            if flow == .manualSteps {
                // UNVERIFIED: on macOS 27.3 the call above is reported to
                // show nothing. It is still made, because it is what lists
                // Origami under "Recently Requested" in the new pane. With
                // no sheet to lead the way, open System Settings directly.
                openSystemSettings()
            }
        } else {
            // The system sheet only appears once per launch. A second click
            // means the user dismissed it, so take them there directly.
            openSystemSettings()
        }
    }

    /// Shows Origami itself in Finder, so it can be dragged into the list in
    /// System Settings when it is not offered there.
    func revealInFinder() {
        actions.reveal(Bundle.main.bundleURL)
    }

    /// Opens System Settings › Privacy & Security › Accessibility.
    ///
    /// UNVERIFIED on macOS 27.3: reports disagree on whether either link
    /// still lands on the right pane, or opens anything. The manual steps in
    /// onboarding therefore name the pane instead of relying on this.
    func openSystemSettings() {
        let candidates = [
            // The long-standing link first: it is the one that still resolves
            // on every release from macOS 13 on.
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility",
            "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility",
        ]
        for string in candidates {
            if let url = URL(string: string), actions.open(url) { return }
        }
    }
}
