// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// What Origami is doing, as Shortcuts sees it.
enum OrigamiStatus: String, Equatable, CaseIterable, Sendable {
    /// Listening for the modifier keys.
    case active
    /// Paused by the user, from the menu or from a shortcut.
    case paused
    /// Not paused, but macOS has not given Origami access to other apps'
    /// windows, so gestures do nothing.
    case needsAccess
}

extension Notification.Name {
    /// Posted on the main thread when something outside the menu pauses or
    /// resumes Origami on purpose, so a timed pause started from the menu
    /// does not later undo it.
    static let origamiPauseSetExternally = Notification.Name("OrigamiPauseSetExternally")
}

/// The one door through which automation reaches the running app.
///
/// App Intents are performed inside the app's own process, but they are
/// created by the system and have no reference to the app's objects. The app
/// delegate hands its settings to `shared` at launch, and the intents talk
/// to that. Changing `AppSettings.isPaused` is all it takes: the gesture
/// pipeline and the menu both observe it.
///
/// Nothing here shows a window or activates the app.
///
/// Use on the main thread.
final class OrigamiControl {
    static let shared = OrigamiControl()

    private weak var settings: AppSettings?
    private var isTrusted: () -> Bool = { true }
    private let fallbackDefaults: UserDefaults
    private let notifications: NotificationCenter

    init(fallbackDefaults: UserDefaults = .standard, notifications: NotificationCenter = .default) {
        self.fallbackDefaults = fallbackDefaults
        self.notifications = notifications
    }

    /// Connects the running app. Called once, at launch.
    func attach(settings: AppSettings, isTrusted: @escaping () -> Bool) {
        self.settings = settings
        self.isTrusted = isTrusted
    }

    var isPaused: Bool {
        // Before the app has finished launching there are no settings yet;
        // the stored value is what they will be created from.
        settings?.isPaused ?? fallbackDefaults.bool(forKey: AppSettings.Key.isPaused)
    }

    var status: OrigamiStatus {
        if isPaused { return .paused }
        return isTrusted() ? .active : .needsAccess
    }

    /// Pauses or resumes, and returns the status afterwards.
    @discardableResult
    func setPaused(_ paused: Bool) -> OrigamiStatus {
        if let settings {
            if settings.isPaused != paused { settings.isPaused = paused }
        } else {
            fallbackDefaults.set(paused, forKey: AppSettings.Key.isPaused)
        }
        notifications.post(name: .origamiPauseSetExternally, object: self)
        return status
    }

    @discardableResult
    func togglePaused() -> OrigamiStatus {
        setPaused(!isPaused)
    }
}
