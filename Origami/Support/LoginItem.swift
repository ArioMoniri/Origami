// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation
import ServiceManagement

/// Launch at login through `SMAppService`, which needs no helper app. The
/// state is always read back from the system, never from a stored
/// preference, so it stays right when the user changes it in System Settings.
final class LoginItem: LoginItemControlling {
    private let service: SMAppService

    init(service: SMAppService = .mainApp) {
        self.service = service
    }

    var isEnabled: Bool {
        service.status == .enabled
    }

    /// `true` when macOS is waiting for the user to allow the login item in
    /// System Settings › General › Login Items.
    var requiresApproval: Bool {
        service.status == .requiresApproval
    }

    @discardableResult
    func setEnabled(_ enabled: Bool) throws -> Bool {
        if enabled {
            if service.status != .enabled {
                try service.register()
            }
            if service.status == .requiresApproval {
                // Only the user can approve it. Take them to the switch.
                SMAppService.openSystemSettingsLoginItems()
            }
        } else if service.status == .enabled || service.status == .requiresApproval {
            try service.unregister()
        }
        return isEnabled
    }
}
