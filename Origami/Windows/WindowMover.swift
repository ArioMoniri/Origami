// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import CoreGraphics
import Foundation

/// What the gesture coordinator needs from whatever moves windows. The real
/// implementation talks to the Accessibility API; tests record the calls.
///
/// All three methods return immediately and may be called from any one
/// thread at a time.
protocol WindowMoving: AnyObject {
    /// Called on an unspecified thread with the target window's frame after
    /// each change, and with `nil` when a gesture ends or finds no target.
    var onFrameChange: ((CGRect?) -> Void)? { get set }
    /// Start a gesture on the window under `point` (Accessibility
    /// coordinates). Finding no suitable window is not an error: the deltas
    /// that follow are simply dropped.
    func begin(at point: CGPoint, bringToFront: Bool, excluding excludedBundleIDs: Set<String>)
    func apply(_ delta: WindowDelta)
    /// End the gesture. With `snapFrame`, the window is placed there.
    func end(snappingTo snapFrame: CGRect?)
    /// In one step, outside any gesture: place the window under `point` as
    /// `snap` says, on the display it is on. A window that cannot be found,
    /// or that has nothing to be restored to, is left alone.
    func snap(at point: CGPoint, to snap: WindowSnap, bringToFront: Bool, excluding excludedBundleIDs: Set<String>)
}

/// Moves and resizes other apps' windows.
///
/// Accessibility calls are synchronous messages to the target app and take
/// as long as that app takes to answer. They are therefore never made on the
/// thread that receives touches. Deltas are added to a pending total; a
/// serial queue takes whatever has accumulated and applies it in one go. A
/// slow app gets fewer, larger steps instead of a growing backlog, and a
/// hung app delays nothing but its own window.
///
/// Stage Manager and tiled windows are allowed for as far as they can be
/// recognised (see `SystemWindowManagement.swift`): a window in the Stage
/// Manager strip is not a target, a snapped window is fitted beside the
/// strip, and a tiled window only leaves its tile on a deliberate gesture.
///
/// The pointer is never moved or hidden.
final class WindowMover: WindowMoving {
    private struct Session {
        let generation: Int
        let window: AXWindow
        var model: WindowFrameModel
        var breakaway: TileBreakaway
    }

    private let queue = DispatchQueue(label: "app.origami.window-mover", qos: .userInteractive)
    private let lock = NSLock()

    // Guarded by `lock`.
    private var generation = 0
    private var pending = WindowDelta.zero
    private var layout = ScreenLayout()
    private var frameHandler: ((CGRect?) -> Void)?

    // Only touched on `queue`.
    private var session: Session?
    private var snapMemory = SnapMemory<WindowKey>()

    /// Identifies a window across gestures.
    private struct WindowKey: Equatable {
        let element: AXUIElement

        static func == (lhs: WindowKey, rhs: WindowKey) -> Bool {
            CFEqual(lhs.element, rhs.element)
        }
    }

    init() {}

    var onFrameChange: ((CGRect?) -> Void)? {
        get { locked { frameHandler } }
        set { locked { frameHandler = newValue } }
    }

    /// The current displays, for keeping windows reachable. Set from the
    /// main thread whenever the arrangement changes.
    var screens: ScreenLayout {
        get { locked { layout } }
        set { locked { layout = newValue } }
    }

    func begin(at point: CGPoint, bringToFront: Bool, excluding excludedBundleIDs: Set<String>) {
        let id: Int = locked {
            generation += 1
            pending = .zero
            return generation
        }
        queue.async { [weak self] in
            self?.startSession(id, at: point, bringToFront: bringToFront, excluding: excludedBundleIDs)
        }
    }

    func apply(_ delta: WindowDelta) {
        guard !delta.isZero else { return }
        let id: Int = locked {
            pending = WindowMover.sum(pending, delta)
            return generation
        }
        // One block per delta, but each takes everything pending, so after a
        // slow call the rest find nothing to do.
        queue.async { [weak self] in
            self?.drain(id)
        }
    }

    func end(snappingTo snapFrame: CGRect?) {
        let (id, last): (Int, WindowDelta) = locked {
            let rest = pending
            pending = .zero
            return (generation, rest)
        }
        queue.async { [weak self] in
            self?.finishSession(id, last: last, snapFrame: snapFrame)
        }
    }

    func snap(at point: CGPoint, to snap: WindowSnap, bringToFront: Bool, excluding excludedBundleIDs: Set<String>) {
        // Anything still pending belongs to a gesture that is over.
        locked {
            generation += 1
            pending = .zero
        }
        queue.async { [weak self] in
            self?.performSnap(snap, at: point, bringToFront: bringToFront, excluding: excludedBundleIDs)
        }
    }

    // MARK: - On `queue`

    private func startSession(_ id: Int, at point: CGPoint, bringToFront: Bool, excluding: Set<String>) {
        closeSession()
        let screens = self.screens
        let stage = StageManagerState.current()
        guard let window = AXWindow.window(at: point, excluding: excluding, screens: screens, stage: stage),
              let frame = window.currentFrame() else {
            report(nil)
            return
        }
        window.suspendEnhancedUserInterface()
        if bringToFront { window.raise() }
        session = Session(generation: id,
                          window: window,
                          model: WindowFrameModel(frame: frame,
                                                  canMove: window.canMove,
                                                  canResize: window.canResize),
                          breakaway: TileBreakaway(isTiled: WindowTiling.tile(of: frame,
                                                                              screens: screens,
                                                                              stage: stage) != nil))
        report(frame)
    }

    private func drain(_ id: Int) {
        guard var current = session, current.generation == id else { return }
        let delta: WindowDelta? = locked {
            // A newer gesture owns what is pending now; leave it alone.
            guard generation == id, !pending.isZero else { return nil }
            let taken = pending
            pending = .zero
            return taken
        }
        guard let taken = delta else { return }
        guard let delta = current.breakaway.pass(taken) else {
            // A tiled window, and not enough travel yet to take it out of
            // its tile.
            session = current
            return
        }
        if let frame = current.model.apply(delta, to: current.window, screens: screens) {
            session = current
            report(frame)
        } else {
            // The window stopped answering: closed, hung, or access revoked.
            closeSession()
            report(nil)
        }
    }

    private func finishSession(_ id: Int, last: WindowDelta, snapFrame: CGRect?) {
        guard var current = session, current.generation == id else { return }
        if !last.isZero, let rest = current.breakaway.pass(last),
           current.model.apply(rest, to: current.window, screens: screens) != nil {
            session = current
        }
        if let snapFrame, current.window.canMove {
            // Beside the Stage Manager strip, when there is one.
            let target = StageManagerState.current().fit(snapFrame, screens: screens).integral
            WindowMover.place(current.window, at: target)
        }
        closeSession()
        report(nil)
    }

    private func performSnap(_ snap: WindowSnap, at point: CGPoint, bringToFront: Bool, excluding: Set<String>) {
        closeSession()
        let screens = self.screens
        let stage = StageManagerState.current()
        guard let window = AXWindow.window(at: point, excluding: excluding, screens: screens, stage: stage),
              window.canMove, let frame = window.currentFrame() else { return }
        let key = WindowKey(element: window.element)

        let goal: CGRect
        switch snap {
        case .target(let target):
            guard let screen = screens.screen(forWindow: frame) else { return }
            // Beside the Stage Manager strip, when there is one.
            goal = stage.fit(target.frame(in: screen.visibleFrame), in: screen.visibleFrame).integral
        case .restore:
            guard let original = snapMemory.takeOriginal(for: key, current: frame) else { return }
            goal = original
        }

        window.suspendEnhancedUserInterface()
        if bringToFront { window.raise() }
        WindowMover.place(window, at: goal)
        if case .target = snap, let landed = window.currentFrame() {
            snapMemory.remember(key, from: frame, landed: landed)
        }
        window.resumeEnhancedUserInterface()
    }

    /// Size, position, size: see `WindowFrameModel.apply`.
    private static func place(_ window: AXWindow, at frame: CGRect) {
        if window.canResize { window.setSize(frame.size) }
        window.setOrigin(frame.origin)
        if window.canResize { window.setSize(frame.size) }
    }

    private func closeSession() {
        session?.window.resumeEnhancedUserInterface()
        session = nil
    }

    private func report(_ frame: CGRect?) {
        onFrameChange?(frame)
    }

    // MARK: - Helpers

    private func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    private static func sum(_ a: WindowDelta, _ b: WindowDelta) -> WindowDelta {
        WindowDelta(dx: a.dx + b.dx, dy: a.dy + b.dy, dw: a.dw + b.dw, dh: a.dh + b.dh)
    }
}
