// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import SwiftUI

/// A settings row label: a title with an optional one-line explanation.
struct SettingLabel: View {
    let title: LocalizedStringKey
    var caption: LocalizedStringKey?

    init(_ title: LocalizedStringKey, caption: LocalizedStringKey? = nil) {
        self.title = title
        self.caption = caption
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            if let caption {
                Text(caption)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct GeneralSettingsTab: View {
    let env: UIEnvironment
    @ObservedObject var settings: AppSettings
    @ObservedObject var permissions: PermissionManager

    @State private var openAtLogin: Bool
    @State private var loginError: String?
    @State private var updatesAutomatically: Bool

    init(env: UIEnvironment) {
        self.env = env
        self.settings = env.settings
        self.permissions = env.permissions
        _openAtLogin = State(initialValue: env.loginItem.isEnabled)
        _updatesAutomatically = State(initialValue: env.actions.automaticallyChecksForUpdates)
    }

    var body: some View {
        Form {
            Section {
                Toggle(isOn: Binding(get: { openAtLogin }, set: { setOpenAtLogin($0) })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Open at login")
                        if let loginError {
                            Text(loginError)
                                .font(.footnote)
                                .foregroundColor(.orange)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                Toggle(isOn: $settings.showHUD) {
                    SettingLabel("Show gesture indicator",
                                 caption: "A small label with the window's size while you move or resize.")
                }
                Toggle(isOn: $settings.bringToFront) {
                    SettingLabel("Bring window to front",
                                 caption: "Raise the window under the pointer when a gesture starts.")
                }
                Toggle(isOn: $settings.hapticFeedback) {
                    SettingLabel("Haptic feedback")
                }
            }

            if env.actions.canCheckForUpdates {
                Section {
                    Toggle(isOn: Binding(get: { updatesAutomatically }, set: { setUpdatesAutomatically($0) })) {
                        SettingLabel("Update automatically",
                                     caption: "Updates install in the background and apply the next time Origami starts.")
                    }
                    HStack {
                        Text("Version \(AppInfo.version)")
                            .foregroundColor(.secondary)
                        Spacer()
                        Button(action: { env.actions.checkForUpdates() }) {
                            Text("Check Now")
                        }
                    }
                } header: {
                    Text("Updates")
                }
            }

            Section {
                permissionRow
            } header: {
                Text("Permission")
            }
        }
        .formStyle(.grouped)
        .frame(width: SettingsTab.general.contentSize.width,
               height: SettingsTab.general.contentSize.height)
        .onAppear {
            openAtLogin = env.loginItem.isEnabled
            updatesAutomatically = env.actions.automaticallyChecksForUpdates
            permissions.refresh()
        }
    }

    @ViewBuilder
    private var permissionRow: some View {
        if permissions.isTrusted {
            HStack {
                Text("Accessibility access")
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .accessibilityHidden(true)
                Text("On")
                    .foregroundColor(.secondary)
            }
            .accessibilityElement(children: .combine)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Accessibility access")
                    Spacer()
                    Text("Off")
                        .foregroundColor(.orange)
                    Button(action: { requestAccess() }) {
                        Text("Open System Settings…")
                    }
                }
                Text("Origami can't move windows until it's turned on. If Origami is already switched on in the list, remove it with the minus button and add it again.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func requestAccess() {
        permissions.startMonitoring()
        permissions.request()
    }

    private func setOpenAtLogin(_ enabled: Bool) {
        do {
            openAtLogin = try env.loginItem.setEnabled(enabled)
            loginError = nil
        } catch {
            // Show what macOS actually has, and say why it did not change.
            openAtLogin = env.loginItem.isEnabled
            loginError = String(localized: "Couldn't change this setting. \(error.localizedDescription)")
        }
    }

    private func setUpdatesAutomatically(_ enabled: Bool) {
        env.actions.automaticallyChecksForUpdates = enabled
        updatesAutomatically = env.actions.automaticallyChecksForUpdates
    }
}
