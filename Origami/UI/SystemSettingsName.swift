// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// Text that names the system's settings app, which is "System Settings"
/// from macOS 13 and "System Preferences" on macOS 12. Each language uses the
/// name macOS itself uses there.
///
/// Only the strings that can appear on macOS 12 have two forms. The manual
/// steps for macOS 27.3 and later always say System Settings.
enum SystemSettingsName {
    /// The button that takes the user to the Accessibility list.
    static var open: String {
        pick(settings: String(localized: "Open System Settings"),
             preferences: String(localized: "Open System Preferences"))
    }

    /// The same, where the button sits beside other controls.
    static var openEllipsis: String {
        pick(settings: String(localized: "Open System Settings…"),
             preferences: String(localized: "Open System Preferences…"))
    }

    /// The menu item shown while Accessibility access is off.
    static var turnOn: String {
        pick(settings: String(localized: "Turn On in System Settings…"),
             preferences: String(localized: "Turn On in System Preferences…"))
    }

    /// The one place the macOS version decides the name.
    private static func pick(settings: @autoclosure () -> String,
                             preferences: @autoclosure () -> String) -> String {
        if #available(macOS 13.0, *) { return settings() }
        return preferences()
    }
}
