// SPDX-License-Identifier: GPL-3.0-or-later

import Combine
import Foundation

/// The modifier keys that arm Origami. Stored as a small bit set so it
/// survives in `UserDefaults` and does not depend on AppKit.
struct ModifierCombo: OptionSet, Codable, Hashable {
    let rawValue: Int

    static let control = ModifierCombo(rawValue: 1 << 0)
    static let option = ModifierCombo(rawValue: 1 << 1)
    static let shift = ModifierCombo(rawValue: 1 << 2)
    static let command = ModifierCombo(rawValue: 1 << 3)
    static let function = ModifierCombo(rawValue: 1 << 4)

    static let `default`: ModifierCombo = [.option, .command]

    /// Combos offered in Settings. A single modifier is deliberately not
    /// offered: it would fire during ordinary typing and clicking.
    static let presets: [ModifierCombo] = [
        [.option, .command],
        [.control, .option],
        [.control, .command],
        [.control, .option, .command],
        [.function, .control],
        [.function, .option],
    ]

    /// Glyphs in the order Apple writes them: fn ⌃ ⌥ ⇧ ⌘.
    var symbols: String {
        var out = ""
        if contains(.function) { out += "fn " }
        if contains(.control) { out += "⌃" }
        if contains(.option) { out += "⌥" }
        if contains(.shift) { out += "⇧" }
        if contains(.command) { out += "⌘" }
        return out.trimmingCharacters(in: .whitespaces)
    }

    /// Spoken name, for VoiceOver and menus.
    var spokenName: String {
        var parts: [String] = []
        if contains(.function) { parts.append("Function") }
        if contains(.control) { parts.append("Control") }
        if contains(.option) { parts.append("Option") }
        if contains(.shift) { parts.append("Shift") }
        if contains(.command) { parts.append("Command") }
        return parts.joined(separator: " + ")
    }
}

/// User preferences. One instance lives for the whole app; views observe it
/// and every change is written straight through to `UserDefaults`.
final class AppSettings: ObservableObject {
    enum Key {
        static let modifiers = "modifiers"
        static let moveSensitivity = "moveSensitivity"
        static let resizeSensitivity = "resizeSensitivity"
        static let bringToFront = "bringToFront"
        static let showHUD = "showHUD"
        static let hapticFeedback = "hapticFeedback"
        static let snapToEdges = "snapToEdges"
        static let singleAxisResize = "singleAxisResize"
        static let threeFingerSwipes = "threeFingerSwipes"
        static let mouseFallback = "mouseFallback"
        static let excludedBundleIDs = "excludedBundleIDs"
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let isPaused = "isPaused"
        static let lastSeenVersion = "lastSeenVersion"
    }

    static let sensitivityRange: ClosedRange<Double> = 0.25...3.0

    private let defaults: UserDefaults

    @Published var modifiers: ModifierCombo { didSet { defaults.set(modifiers.rawValue, forKey: Key.modifiers) } }
    /// Multiplier on finger travel when moving a window. 1 is the default feel.
    @Published var moveSensitivity: Double { didSet { defaults.set(moveSensitivity, forKey: Key.moveSensitivity) } }
    /// Multiplier on finger spread when resizing a window.
    @Published var resizeSensitivity: Double { didSet { defaults.set(resizeSensitivity, forKey: Key.resizeSensitivity) } }
    /// Raise the window being moved or resized. Off leaves background windows in the background.
    @Published var bringToFront: Bool { didSet { defaults.set(bringToFront, forKey: Key.bringToFront) } }
    /// Show the small on-screen overlay while a gesture is active.
    @Published var showHUD: Bool { didSet { defaults.set(showHUD, forKey: Key.showHUD) } }
    @Published var hapticFeedback: Bool { didSet { defaults.set(hapticFeedback, forKey: Key.hapticFeedback) } }
    /// Dropping a window against a screen edge fills that half or corner.
    @Published var snapToEdges: Bool { didSet { defaults.set(snapToEdges, forKey: Key.snapToEdges) } }
    /// A pinch that runs mainly left-right or up-down changes only the
    /// width or only the height.
    @Published var singleAxisResize: Bool { didSet { defaults.set(singleAxisResize, forKey: Key.singleAxisResize) } }
    /// A three-finger swipe while armed snaps the window under the pointer:
    /// left or right to a half, up to fill the screen, down to put it back.
    @Published var threeFingerSwipes: Bool { didSet { defaults.set(threeFingerSwipes, forKey: Key.threeFingerSwipes) } }
    /// Holding the modifier keys and dragging with a mouse button moves
    /// (left button) or resizes (right button) the window under the pointer.
    @Published var mouseFallback: Bool { didSet { defaults.set(mouseFallback, forKey: Key.mouseFallback) } }
    /// Apps Origami never touches, by bundle identifier.
    @Published var excludedBundleIDs: [String] { didSet { defaults.set(excludedBundleIDs, forKey: Key.excludedBundleIDs) } }
    @Published var hasCompletedOnboarding: Bool { didSet { defaults.set(hasCompletedOnboarding, forKey: Key.hasCompletedOnboarding) } }
    @Published var isPaused: Bool { didSet { defaults.set(isPaused, forKey: Key.isPaused) } }
    /// The version whose "what's new" note the user has already seen.
    @Published var lastSeenVersion: String { didSet { defaults.set(lastSeenVersion, forKey: Key.lastSeenVersion) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        defaults.register(defaults: [
            Key.modifiers: ModifierCombo.default.rawValue,
            Key.moveSensitivity: 1.0,
            Key.resizeSensitivity: 1.0,
            Key.bringToFront: true,
            Key.showHUD: true,
            Key.hapticFeedback: true,
            Key.snapToEdges: false,
            Key.singleAxisResize: false,
            Key.threeFingerSwipes: false,
            Key.mouseFallback: false,
        ])
        let storedModifiers = ModifierCombo(rawValue: defaults.integer(forKey: Key.modifiers))
        modifiers = storedModifiers.isEmpty ? .default : storedModifiers
        moveSensitivity = AppSettings.clamp(defaults.double(forKey: Key.moveSensitivity))
        resizeSensitivity = AppSettings.clamp(defaults.double(forKey: Key.resizeSensitivity))
        bringToFront = defaults.bool(forKey: Key.bringToFront)
        showHUD = defaults.bool(forKey: Key.showHUD)
        hapticFeedback = defaults.bool(forKey: Key.hapticFeedback)
        snapToEdges = defaults.bool(forKey: Key.snapToEdges)
        singleAxisResize = defaults.bool(forKey: Key.singleAxisResize)
        threeFingerSwipes = defaults.bool(forKey: Key.threeFingerSwipes)
        mouseFallback = defaults.bool(forKey: Key.mouseFallback)
        excludedBundleIDs = defaults.stringArray(forKey: Key.excludedBundleIDs) ?? []
        hasCompletedOnboarding = defaults.bool(forKey: Key.hasCompletedOnboarding)
        isPaused = defaults.bool(forKey: Key.isPaused)
        lastSeenVersion = defaults.string(forKey: Key.lastSeenVersion) ?? ""
    }

    func resetGestureTuning() {
        moveSensitivity = 1.0
        resizeSensitivity = 1.0
    }

    private static func clamp(_ value: Double) -> Double {
        guard value.isFinite, value > 0 else { return 1.0 }
        return min(max(value, sensitivityRange.lowerBound), sensitivityRange.upperBound)
    }
}
