// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import SwiftUI

struct OnboardingView: View {
    @ObservedObject var model: OnboardingModel
    @ObservedObject var settings: AppSettings

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Namespace private var dotNamespace

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                stage
                    .id(model.step)
                    .transition(stepTransition(delay: 0))
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 180, idealHeight: 220, maxHeight: 220)
            .background(Color.primary.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            ZStack {
                textBlock
                    .id(model.step)
                    .transition(stepTransition(delay: 0.04))
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 16)
            .fixedSize(horizontal: false, vertical: true)
            .layoutPriority(1)

            Spacer(minLength: 4)

            footer
                .frame(height: 52)
        }
        .padding(.horizontal, 32)
        .padding(.top, 32)
        .padding(.bottom, 8)
        .frame(width: 520, height: 420)
        .background {
            if reduceTransparency {
                Color(nsColor: .windowBackgroundColor)
            } else {
                Rectangle().fill(.regularMaterial)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: Stage

    @ViewBuilder
    private var stage: some View {
        switch model.step {
        case .practice:
            ZStack(alignment: .bottom) {
                PracticeStage(model: model.practice, state: model.env.state, modifiers: settings.modifiers)
                    .padding(.bottom, 44)
                HeldKeyCaps(model: model.practice, modifiers: settings.modifiers)
                    .padding(.bottom, 10)
            }
        case .permission:
            if showsManualSteps {
                ManualPermissionSteps()
            } else {
                PermissionFacsimile(granted: model.granted)
            }
        case .ready:
            MenuBarFacsimile()
        }
    }

    /// The numbered instructions replace the picture of the switch until
    /// access is granted, on a macOS that no longer adds Origami to the list
    /// itself.
    private var showsManualSteps: Bool {
        model.usesManualSteps && !model.granted
    }

    // MARK: Text

    private var keys: String {
        settings.modifiers.symbols
    }

    private var title: String {
        switch model.step {
        case .practice:
            return String(localized: "Hold \(keys) and touch the trackpad")
        case .permission:
            if model.granted { return String(localized: "Access granted") }
            return model.usesManualSteps
                ? String(localized: "Add Origami in System Settings")
                : String(localized: "Let Origami move your windows")
        case .ready:
            return String(localized: "Origami is in your menu bar")
        }
    }

    private var bodyText: String {
        switch model.step {
        case .practice:
            return String(localized: "One finger moves the sheet. Two fingers, pinched or spread, resize it. It works the same way on any window.")
        case .permission:
            if showsManualSteps {
                return String(localized: "This version of macOS no longer offers to add Origami for you. This window continues on its own once access is on.")
            }
            return String(localized: "macOS asks for Accessibility access before any app can move or resize other apps' windows. Origami uses it only for that.")
        case .ready:
            if model.skippedPermission {
                return String(localized: "Origami will ask for access again the first time you hold \(keys). Until then it stays out of the way.")
            }
            return String(localized: "Hold \(keys) over any window to move or resize it. Change the keys and sensitivity in Settings.")
        }
    }

    private var textBlock: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.title2.weight(.semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            Text(bodyText)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 400)

            extras
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var extras: some View {
        switch model.step {
        case .practice:
            if model.hasTrackpad {
                PracticeChecklist(model: model.practice)
            } else {
                Text("No trackpad is connected. You can drag the sheet with the mouse, but Origami needs a trackpad to work.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .permission:
            if showsManualSteps {
                Button(action: { model.revealInFinder() }) {
                    Text("Reveal Origami in Finder")
                }
                .controlSize(.small)
                .help(Text("Shows the Origami app so you can drag it into the list in System Settings."))
            } else if model.isWaiting {
                Text("Turn on Origami in the list. This window will continue on its own.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
        case .ready:
            if model.isFirstRun {
                Toggle(isOn: $model.openAtLogin) {
                    Text("Open Origami at login")
                }
                .toggleStyle(.checkbox)
            }
        }
    }

    // MARK: Footer

    private var primaryTitle: String {
        switch model.step {
        case .practice:
            return model.isLastStep ? String(localized: "Done") : String(localized: "Continue")
        case .permission:
            if model.granted { return String(localized: "Access granted") }
            // The manual steps keep the button, so System Settings can be
            // opened again; the spinner beside it shows Origami is waiting.
            return model.isWaiting && !model.usesManualSteps
                ? String(localized: "Waiting for access…")
                : String(localized: "Open System Settings")
        case .ready:
            return String(localized: "Done")
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            if model.steps.count > 1 {
                progressDots
            }
            Spacer(minLength: 8)

            if model.step == .permission, model.isWaiting {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityHidden(true)
            }

            if model.step == .permission, !model.granted {
                Button(action: { model.notNow() }) {
                    Text("Not now")
                }
                .buttonStyle(.link)
                .keyboardShortcut(.cancelAction)
            } else if model.step == .ready {
                Button(action: { model.openSettings() }) {
                    Text("Open Settings")
                }
                .buttonStyle(.link)
            }

            Button(action: { model.primaryAction() }) {
                Text(primaryTitle)
                    .origamiOpacityContentTransition()
                    .frame(minWidth: 84)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
            .disabled(model.step == .permission
                      && (model.granted || (model.isWaiting && !model.usesManualSteps)))
            .animation(OrigamiMotion.fade, value: primaryTitle)
        }
    }

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(Array(model.steps.indices), id: \.self) { position in
                if position == model.index {
                    if reduceMotion {
                        Capsule()
                            .fill(Color.primary)
                            .frame(width: 18, height: 6)
                    } else {
                        Capsule()
                            .fill(Color.primary)
                            .frame(width: 18, height: 6)
                            .matchedGeometryEffect(id: "dot", in: dotNamespace)
                    }
                } else {
                    Circle()
                        .fill(Color.primary.opacity(0.2))
                        .frame(width: 6, height: 6)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Step \(model.index + 1) of \(model.steps.count)"))
    }

    // MARK: Motion

    private func stepTransition(delay: Double) -> AnyTransition {
        if reduceMotion {
            return AnyTransition.opacity.animation(OrigamiMotion.reduced)
        }
        let insertion = AnyTransition.opacity.combined(with: AnyTransition.offset(x: 24, y: 0))
        let removal = AnyTransition.opacity.combined(with: AnyTransition.offset(x: -24, y: 0))
        return AnyTransition.asymmetric(insertion: insertion, removal: removal)
            .animation(OrigamiMotion.snappy.delay(delay))
    }
}

// MARK: - Step 1 pieces

/// "Move" and "Resize", ticked the first time each is done. Never a gate.
struct PracticeChecklist: View {
    @ObservedObject var model: PracticeModel

    var body: some View {
        HStack(spacing: 24) {
            item(String(localized: "Move"), done: model.didMove)
            item(String(localized: "Resize"), done: model.didResize)
        }
    }

    private func item(_ title: String, done: Bool) -> some View {
        HStack(spacing: 6) {
            ZStack {
                if done {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .transition(AnyTransition.scale(scale: 0.8).combined(with: .opacity))
                } else {
                    Image(systemName: "circle")
                        .foregroundColor(.secondary)
                }
            }
            Text(title)
                .foregroundColor(done ? Color.primary : Color.secondary)
        }
        .font(.callout)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title))
        .accessibilityValue(done ? Text("Done") : Text("Not done yet"))
    }
}

// MARK: - Step 2 pieces

/// A quiet copy of the one System Settings row the user has to switch on.
struct PermissionFacsimile: View {
    let granted: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)
        HStack(spacing: 12) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 32, height: 32)
            Text(verbatim: "Origami")
                .font(.body)
            Spacer()
            if granted {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.green)
                    .transition(reduceMotion
                                ? AnyTransition.opacity
                                : AnyTransition.scale(scale: 0.5).combined(with: .opacity))
            }
            drawnSwitch
        }
        .padding(.horizontal, 16)
        .frame(width: 320, height: 56)
        .background(shape.fill(Color(nsColor: .textBackgroundColor)))
        .overlay(shape.strokeBorder(origamiSeparator(contrast), lineWidth: 1))
        .animation(reduceMotion
                   ? OrigamiMotion.reduced
                   : Animation.spring(response: 0.35, dampingFraction: 0.6),
                   value: granted)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(granted
                            ? Text("Origami is switched on in Accessibility settings")
                            : Text("Origami is switched off in Accessibility settings"))
    }

    private var drawnSwitch: some View {
        Capsule()
            .fill(granted ? Color.green : Color.primary.opacity(0.2))
            .frame(width: 38, height: 22)
            .overlay(
                Circle()
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.15), radius: 1, x: 0, y: 1)
                    .frame(width: 18, height: 18)
                    .offset(x: granted ? 8 : -8)
            )
    }
}

/// The steps for adding Origami by hand, for a macOS that no longer adds it
/// to the list when asked (27.3 and later; see `PermissionFlow`).
///
/// UNVERIFIED: the names used here ("System & App Protection Override",
/// "Override System Protections") are the ones reported from the 27.3 betas
/// and may differ in the release.
struct ManualPermissionSteps: View {
    private var steps: [String] {
        [
            String(localized: "In System Settings, open Privacy & Security, then System & App Protection Override."),
            String(localized: "Click the add button (+) and choose Origami. If it is not listed, drag it in from Finder."),
            String(localized: "Choose Override System Protections, then confirm each warning."),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(steps.enumerated()), id: \.offset) { item in
                let position = item.offset
                let text = item.element
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(verbatim: "\(position + 1)")
                        .font(.callout.weight(.semibold).monospacedDigit())
                        .foregroundColor(.secondary)
                        .frame(width: 16, alignment: .trailing)
                        .accessibilityHidden(true)
                    Text(text)
                        .font(.callout)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Step \(position + 1) of \(steps.count): \(text)"))
            }
        }
        .frame(maxWidth: 380, alignment: .leading)
        .padding(.horizontal, 16)
    }
}

// MARK: - Step 3 pieces

/// The right-hand end of a menu bar with Origami's glyph picked out, so
/// people know where the app went (there is no Dock icon).
struct MenuBarFacsimile: View {
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Spacer()
                Image("StatusBarItemImage")
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 16, height: 16)
                    .foregroundColor(Color(nsColor: .alternateSelectedControlTextColor))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.accentColor))
                Image(systemName: "wifi")
                Image(systemName: "magnifyingglass")
                Text(verbatim: "9:41")
                    .font(.callout.monospacedDigit())
            }
            .font(.system(size: 13))
            .foregroundColor(.secondary)
            .padding(.horizontal, 16)
            .frame(height: 30)
            .background(Color(nsColor: .textBackgroundColor).opacity(0.7))

            Rectangle()
                .fill(origamiSeparator(contrast))
                .frame(height: 1)

            Spacer()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("The Origami icon at the right of the menu bar"))
    }
}
