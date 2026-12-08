// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import Combine
import CoreGraphics
import Foundation

/// Where the mouse fallback sends its gestures. `GestureCoordinator` is the
/// real one; tests record the calls. Called from any thread, in order.
protocol PointerGestureSink: AnyObject {
    func pointerGestureBegan(_ kind: GestureKind, at point: CGPoint)
    func pointerGestureChanged(_ update: GestureUpdate)
    func pointerGestureEnded()
}

extension GestureCoordinator: PointerGestureSink {}

/// The mouse fallback, for Macs without a trackpad: with the modifier keys
/// held, drag with the left button to move the window under the pointer and
/// with the right button to resize it from the nearest corner. The no-keys
/// modes (`MouseMode`) use the middle button, or the right button held
/// still for a moment, instead.
///
///     MouseEventTap ─▶ MouseFallback (which events are ours) ─▶ PointerGestureSink
///
/// Scrolling is never held up: scroll events are only watched, by a
/// listen-only tap that cannot delay or change them, and only in the no-keys
/// modes, where a scroll tells a press waiting to become a drag that it was
/// not one.
///
/// The gestures go through the gesture coordinator, so they share the window
/// mover, the indicator and snapping with the trackpad gestures and can
/// never run at the same time as one.
///
/// Threads. Mouse events arrive on the tap's thread and are answered there.
/// The hold of the right-button mode is timed on a queue of its own.
/// Settings are read on the main thread and copied across as a value. One
/// lock guards that value and the state machine.
final class MouseFallbackController {
    /// What the tap's thread needs to know, as a value that can cross threads.
    struct Configuration: Equatable {
        var isEnabled = false
        var mode = MouseMode.modifierKeys
        var combo = ModifierCombo.default
        var isPaused = false
        var isTrusted = false
        var isPracticing = false
        var excludedBundleIDs: Set<String> = []

        /// Origami may take a mouse press at all.
        var isUsable: Bool { isEnabled && isTrusted && !isPaused && !isPracticing }
    }

    /// Marks the clicks Origami posts itself, so its own tap lets them by.
    static let syntheticEventMarker: Int64 = 0x4F52_4947

    private let settings: AppSettings
    private let state: AppState
    private let permissions: PermissionManager
    private weak var sink: PointerGestureSink?
    private let probe: (CGPoint, Set<String>) -> CGRect?
    private let isFullScreen: (CGRect) -> Bool
    private let scheduleHold: (TimeInterval, @escaping () -> Void) -> Void

    // Main thread only.
    private var tap: MouseEventTap?
    /// The mode `tap` was made for: each listens only to its own buttons.
    private var tapMode: MouseMode?
    /// Watches scrolling, listen-only, in the no-keys modes.
    private var scrollTap: MouseEventTap?
    private var cancellables: Set<AnyCancellable> = []
    private var hasStarted = false

    // Guarded by `lock`.
    private let lock = NSLock()
    private var configuration = Configuration()
    private var machine = MouseFallback()

    /// Create on the main thread.
    init(settings: AppSettings,
         state: AppState,
         permissions: PermissionManager,
         sink: PointerGestureSink,
         probe: @escaping (CGPoint, Set<String>) -> CGRect? = { WindowProbe.target(at: $0, excluding: $1) },
         isFullScreen: @escaping (CGRect) -> Bool = { WindowProbe.coversWholeDisplay($0) },
         scheduleHold: @escaping (TimeInterval, @escaping () -> Void) -> Void = MouseFallbackController.scheduleOnTimerQueue) {
        self.settings = settings
        self.state = state
        self.permissions = permissions
        self.sink = sink
        self.probe = probe
        self.isFullScreen = isFullScreen
        self.scheduleHold = scheduleHold
    }

    deinit {
        tap?.stop()
        scrollTap?.stop()
    }

    private static let timerQueue = DispatchQueue(label: "app.origami.mouse-hold", qos: .userInteractive)

    static func scheduleOnTimerQueue(after delay: TimeInterval, _ work: @escaping () -> Void) {
        timerQueue.asyncAfter(deadline: .now() + delay, execute: work)
    }

    // MARK: - Lifecycle (main thread)

    func start() {
        guard !hasStarted else { return }
        hasStarted = true

        settings.objectWillChange
            .sink { [weak self] _ in
                // Fires before the change lands; read the values afterwards.
                DispatchQueue.main.async { self?.refresh() }
            }
            .store(in: &cancellables)
        state.$isPracticing
            .removeDuplicates()
            .sink { [weak self] _ in
                DispatchQueue.main.async { self?.refresh() }
            }
            .store(in: &cancellables)
        permissions.$isTrusted
            .removeDuplicates()
            .sink { [weak self] _ in
                DispatchQueue.main.async { self?.refresh() }
            }
            .store(in: &cancellables)
        refresh()
    }

    func stop() {
        guard hasStarted else { return }
        hasStarted = false
        cancellables.removeAll()
        apply(Configuration())
        tap?.stop()
        tap = nil
        tapMode = nil
        scrollTap?.stop()
        scrollTap = nil
    }

    private func refresh() {
        guard hasStarted else { return }
        let latest = Configuration(isEnabled: settings.mouseFallback,
                                   mode: settings.mouseMode,
                                   combo: settings.modifiers,
                                   isPaused: settings.isPaused,
                                   isTrusted: permissions.isTrusted,
                                   isPracticing: state.isPracticing,
                                   excludedBundleIDs: Set(settings.excludedBundleIDs))
        apply(latest)

        // The tap sees every mouse press in the session, so it only exists
        // while it has something to do. It must also be gone before the
        // permission is: a tap left behind without it can hold up input.
        let wanted = latest.isEnabled && latest.isTrusted && !latest.isPaused
        if let existing = tap, !wanted || tapMode != latest.mode {
            existing.stop()
            tap = nil
            tapMode = nil
        }
        if wanted, tap == nil {
            let created = MouseEventTap(events: MouseFallbackController.events(for: latest.mode),
                                        handler: { [weak self] type, event in
                                            self?.handle(type, event) ?? false
                                        },
                                        onInterruption: { [weak self] in
                                            self?.tapWasInterrupted()
                                        })
            // Refused if the permission was withdrawn a moment ago. The
            // next change tries again.
            if created.start() {
                tap = created
                tapMode = latest.mode
            }
        }

        let wantsScroll = wanted && !latest.mode.usesKeys
        if wantsScroll, scrollTap == nil {
            let created = MouseEventTap(events: [.scrollWheel],
                                        listenOnly: true,
                                        handler: { [weak self] _, event in
                                            self?.scrolled(event)
                                            return false
                                        },
                                        onInterruption: {})
            if created.start() { scrollTap = created }
        } else if !wantsScroll, let existing = scrollTap {
            existing.stop()
            scrollTap = nil
        }
    }

    /// The mouse events each mode needs to see, and no more.
    static func events(for mode: MouseMode) -> [CGEventType] {
        switch mode {
        case .modifierKeys:
            return [.leftMouseDown, .leftMouseDragged, .leftMouseUp,
                    .rightMouseDown, .rightMouseDragged, .rightMouseUp,
                    .flagsChanged]
        case .middleButton:
            return [.otherMouseDown, .otherMouseDragged, .otherMouseUp]
        case .rightHold:
            return [.rightMouseDown, .rightMouseDragged, .rightMouseUp]
        }
    }

    // MARK: - Decisions (any thread)

    /// Replaces the configuration. A drag in progress that is no longer
    /// allowed ends here.
    func apply(_ latest: Configuration) {
        lock.lock()
        defer { lock.unlock() }
        guard latest != configuration else { return }
        let modeChanged = latest.mode != configuration.mode
        configuration = latest
        if !latest.isUsable || modeChanged { deliver(machine.disarm()) }
    }

    /// One mouse event. `held` is the modifier keys down at the time.
    /// Returns whether to swallow the event, and any click or press to hand
    /// back to the app under the pointer.
    func process(_ input: MouseFallback.Input, held: ModifierCombo) -> (consume: Bool, clicks: [MouseFallback.Effect]) {
        lock.lock()
        defer { lock.unlock() }

        let config = configuration
        let usesKeys = config.mode.usesKeys
        if usesKeys, input.button == nil {
            // Scrolls and hold timers are for the no-keys modes. The
            // modifier keys mode works as it always has.
            return (false, [])
        }
        if machine.ownsButton,
           !config.isUsable || (usesKeys && !MouseFallbackController.stillHeld(held, combo: config.combo)) {
            deliver(machine.disarm())
        }
        let armed: Bool
        switch (config.mode, input.button) {
        case (.modifierKeys, .left), (.modifierKeys, .right):
            armed = config.isUsable && ModifierArming.matches(held, combo: config.combo)
        case (.middleButton, .middle), (.rightHold, .right):
            armed = config.isUsable
        default:
            armed = false
        }
        let pressBefore = machine.pressNumber
        let result = machine.handle(input, armed: armed, holdFirst: config.mode == .rightHold) { [probe, isFullScreen] point in
            guard let frame = probe(point, config.excludedBundleIDs) else { return nil }
            // Without keys, a press in a full-screen app (a browser's
            // autoscroll, a game) must stay the app's: Origami cannot move
            // a full-screen window anyway.
            if !usesKeys, isFullScreen(frame) { return nil }
            return frame
        }
        if machine.isHolding, machine.pressNumber != pressBefore {
            let press = machine.pressNumber
            scheduleHold(MouseFallback.holdDelay) { [weak self] in
                self?.holdElapsed(press: press)
            }
        }
        return (result.consume, deliver(result.effects))
    }

    /// The hold timer of press number `press` ran out.
    func holdElapsed(press: Int) {
        let handedBack = process(.holdElapsed(press: press), held: [])
        assert(handedBack.clicks.isEmpty)
    }

    /// The modifier keys changed with no mouse event to carry the news.
    func modifiersChanged(held: ModifierCombo) {
        lock.lock()
        defer { lock.unlock() }
        guard configuration.mode.usesKeys else { return }
        if machine.ownsButton, !MouseFallbackController.stillHeld(held, combo: configuration.combo) {
            deliver(machine.disarm())
        }
    }

    /// The tap was off for a while: a release may have been missed.
    func tapWasInterrupted() {
        lock.lock()
        defer { lock.unlock() }
        deliver(machine.reset())
    }

    /// A drag carries on while the combo is held, whatever else is added:
    /// only letting go of one of its keys ends it.
    static func stillHeld(_ held: ModifierCombo, combo: ModifierCombo) -> Bool {
        !combo.isEmpty && ModifierArming.normalized(held, for: combo).isSuperset(of: combo)
    }

    /// Sends gesture effects to the sink and returns the rest (clicks and
    /// presses to hand back). Call with `lock` held, which keeps the sink's calls in
    /// order; the sink only ever queues work.
    @discardableResult
    private func deliver(_ effects: [MouseFallback.Effect]) -> [MouseFallback.Effect] {
        var clicks: [MouseFallback.Effect] = []
        for effect in effects {
            switch effect {
            case .began(let kind, let point): sink?.pointerGestureBegan(kind, at: point)
            case .changed(let update): sink?.pointerGestureChanged(update)
            case .ended: sink?.pointerGestureEnded()
            case .click, .press: clicks.append(effect)
            }
        }
        return clicks
    }

    // MARK: - Events (tap thread)

    /// A scroll, seen by the listen-only tap. Never held up or changed.
    private func scrolled(_ event: CGEvent) {
        let outcome = process(.scrolled, held: [])
        MouseFallbackController.post(outcome.clicks, flags: event.flags)
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) -> Bool {
        // Origami's own handed-back clicks.
        if event.getIntegerValueField(.eventSourceUserData) == MouseFallbackController.syntheticEventMarker {
            return false
        }
        let held = ModifierCombo(cgFlags: event.flags)
        let input: MouseFallback.Input
        switch type {
        case .flagsChanged:
            modifiersChanged(held: held)
            return false
        case .leftMouseDown: input = .down(.left, at: event.location)
        case .leftMouseDragged: input = .dragged(.left, to: event.location)
        case .leftMouseUp: input = .up(.left)
        case .rightMouseDown: input = .down(.right, at: event.location)
        case .rightMouseDragged: input = .dragged(.right, to: event.location)
        case .rightMouseUp: input = .up(.right)
        case .otherMouseDown, .otherMouseDragged, .otherMouseUp:
            // Only the middle button; side buttons (back, forward) pass.
            guard event.getIntegerValueField(.mouseEventButtonNumber) == MouseFallbackController.middleButtonNumber else {
                return false
            }
            switch type {
            case .otherMouseDown: input = .down(.middle, at: event.location)
            case .otherMouseDragged: input = .dragged(.middle, to: event.location)
            default: input = .up(.middle)
            }
        default: return false
        }

        let outcome = process(input, held: held)
        MouseFallbackController.post(outcome.clicks, flags: event.flags)
        return outcome.consume
    }

    private static func post(_ handedBack: [MouseFallback.Effect], flags: CGEventFlags) {
        for effect in handedBack {
            switch effect {
            case .click(let button, let point): postClick(button, at: point, flags: flags)
            case .press(let button, let point): postClick(button, at: point, flags: flags, pressOnly: true)
            default: break
            }
        }
    }

    /// The `mouseEventButtonNumber` of the middle button.
    static let middleButtonNumber: Int64 = 2

    /// Delivers the click that a press and release without a drag stood for,
    /// or with `pressOnly` just the press, when the rest of the button's
    /// events are going through by themselves.
    private static func postClick(_ button: MouseFallback.Button,
                                  at point: CGPoint,
                                  flags: CGEventFlags,
                                  pressOnly: Bool = false) {
        let source = CGEventSource(stateID: .combinedSessionState)
        var types: [CGEventType]
        let cgButton: CGMouseButton
        switch button {
        case .left: types = [.leftMouseDown, .leftMouseUp]; cgButton = .left
        case .right: types = [.rightMouseDown, .rightMouseUp]; cgButton = .right
        case .middle: types = [.otherMouseDown, .otherMouseUp]; cgButton = .center
        }
        if pressOnly { types.removeLast() }
        for type in types {
            guard let event = CGEvent(mouseEventSource: source,
                                      mouseType: type,
                                      mouseCursorPosition: point,
                                      mouseButton: cgButton) else { return }
            event.flags = flags
            event.setIntegerValueField(.mouseEventClickState, value: 1)
            if button == .middle {
                event.setIntegerValueField(.mouseEventButtonNumber, value: middleButtonNumber)
            }
            event.setIntegerValueField(.eventSourceUserData, value: syntheticEventMarker)
            event.post(tap: .cgSessionEventTap)
        }
    }
}
