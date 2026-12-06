// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import Foundation
import Sparkle

/// Automatic updates through Sparkle 2.
///
/// Sparkle is only started when the build carries a feed URL and a public
/// signing key. Local and CI builds leave those two Info.plist values empty,
/// and in that case this object does nothing and reports that updates are
/// unavailable, rather than letting Sparkle put up a configuration error.
///
/// Updates download and install quietly in the background
/// (`SUAutomaticallyUpdate` in Info.plist); the user is only asked when
/// macOS needs their authorisation.
final class UpdaterController {
    private let controller: SPUStandardUpdaterController?

    init(bundle: Bundle = .main) {
        if UpdaterController.isConfigured(bundle.infoDictionary) {
            controller = SPUStandardUpdaterController(startingUpdater: true,
                                                      updaterDelegate: nil,
                                                      userDriverDelegate: nil)
        } else {
            controller = nil
        }
    }

    /// Whether an Info.plist has what Sparkle needs: a non-empty `SUFeedURL`
    /// that is an https URL and a non-empty `SUPublicEDKey`. A build setting
    /// that was never filled in shows up as an empty string or as a literal
    /// `$(NAME)`; both count as missing.
    static func isConfigured(_ info: [String: Any]?) -> Bool {
        func value(_ key: String) -> String? {
            guard let raw = info?[key] as? String else { return nil }
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, !trimmed.contains("$(") else { return nil }
            return trimmed
        }
        guard let feed = value("SUFeedURL"),
              let url = URL(string: feed),
              url.scheme?.lowercased() == "https",
              url.host?.isEmpty == false,
              value("SUPublicEDKey") != nil else { return false }
        return true
    }

    /// `false` when this build has no update feed.
    var canCheckForUpdates: Bool {
        controller != nil
    }

    var automaticallyChecksForUpdates: Bool {
        get { controller?.updater.automaticallyChecksForUpdates ?? false }
        set { controller?.updater.automaticallyChecksForUpdates = newValue }
    }

    /// The user-initiated check behind "Check for Updates…".
    func checkForUpdates() {
        guard let controller else { return }
        // A menu-bar app is not frontmost; bring Sparkle's window forward.
        NSApp.activate(ignoringOtherApps: true)
        controller.checkForUpdates(nil)
    }
}
