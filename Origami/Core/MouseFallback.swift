// SPDX-License-Identifier: GPL-3.0-or-later

import CoreGraphics
import Foundation

/// The corner of a window that a mouse resize drags. The opposite corner
/// stays where it is.
enum ResizeCorner: String, Equatable, CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight

    /// The corner of `frame` closest to `point`. Both are in Accessibility
    /// coordinates (origin top-left, y grows downward).
    static func nearest(to point: CGPoint, in frame: CGRect) -> ResizeCorner {
        let left = point.x < frame.midX
        let top = point.y < frame.midY
        switch (left, top) {
        case (true, true): return .topLeft
        case (false, true): return .topRight
        case (true, false): return .bottomLeft
        case (false, false): return .bottomRight
        }
    }

    /// The change to a window when this corner is dragged by `(dx, dy)`.
    func delta(dx: CGFloat, dy: CGFloat) -> WindowDelta {
        switch self {
        case .topLeft: return WindowDelta(dx: dx, dy: dy, dw: -dx, dh: -dy)
        case .topRight: return WindowDelta(dx: 0, dy: dy, dw: dx, dh: -dy)
        case .bottomLeft: return WindowDelta(dx: dx, dy: 0, dw: -dx, dh: dy)
        case .bottomRight: return WindowDelta(dx: 0, dy: 0, dw: dx, dh: dy)
        }
    }
}

/// Which edges of a window a resize drags: one edge, or two at a corner.
/// The edges not dragged stay where they are.
struct ResizeHandle: Equatable {
    enum Horizontal: Equatable { case left, right }
    enum Vertical: Equatable { case top, bottom }

    var horizontal: Horizontal?
    var vertical: Vertical?

    init(horizontal: Horizontal? = nil, vertical: Vertical? = nil) {
        self.horizontal = horizontal
        self.vertical = vertical
    }

    init(_ corner: ResizeCorner) {
        switch corner {
        case .topLeft: self.init(horizontal: .left, vertical: .top)
        case .topRight: self.init(horizontal: .right, vertical: .top)
        case .bottomLeft: self.init(horizontal: .left, vertical: .bottom)
        case .bottomRight: self.init(horizontal: .right, vertical: .bottom)
        }
    }

    static let top = ResizeHandle(vertical: .top)
    static let bottom = ResizeHandle(vertical: .bottom)
    static let left = ResizeHandle(horizontal: .left)
    static let right = ResizeHandle(horizontal: .right)

    /// The change to a window when this handle is dragged by `(dx, dy)`.
    /// Movement along an axis with no dragged edge is ignored.
    func delta(dx: CGFloat, dy: CGFloat) -> WindowDelta {
        var delta = WindowDelta.zero
        switch horizontal {
        case .left: delta.dx = dx; delta.dw = -dx
        case .right: delta.dw = dx
        case nil: break
        }
        switch vertical {
        case .top: delta.dy = dy; delta.dh = -dy
        case .bottom: delta.dh = dy
        case nil: break
        }
        return delta
    }
}

/// What a drag does to a window, decided by where on the window it starts.
enum WindowGrip: Equatable {
    case move
    case resize(ResizeHandle)

    /// How much of the window's width and height, on each side, counts as
    /// its edge.
    static let edgeFraction: CGFloat = 0.25

    /// For the middle button, where nothing else says what a drag is for:
    /// in the middle of the window it moves the window; in the outer
    /// quarter on a side it drags that edge, and in a corner both edges.
    /// `point` and `frame` are in Accessibility coordinates.
    static func pick(at point: CGPoint, in frame: CGRect) -> WindowGrip {
        guard frame.width > 0, frame.height > 0 else { return .move }
        let fx = (point.x - frame.minX) / frame.width
        let fy = (point.y - frame.minY) / frame.height
        var handle = ResizeHandle()
        if fx < edgeFraction { handle.horizontal = .left } else if fx > 1 - edgeFraction { handle.horizontal = .right }
        if fy < edgeFraction { handle.vertical = .top } else if fy > 1 - edgeFraction { handle.vertical = .bottom }
        return handle == ResizeHandle() ? .move : .resize(handle)
    }

    var gesture: GestureKind {
        if case .move = self { return .move }
        return .resize
    }

    func update(dx: CGFloat, dy: CGFloat) -> GestureUpdate {
        switch self {
        case .move: return GestureUpdate(kind: .move, delta: WindowDelta(dx: dx, dy: dy))
        case .resize(let handle): return GestureUpdate(kind: .resize, delta: handle.delta(dx: dx, dy: dy))
        }
    }
}

/// How the mouse moves and resizes windows when "Use with a mouse" is on.
enum MouseMode: String, CaseIterable {
    /// Hold the modifier keys and drag with the left button to move, the
    /// right button to resize. The original behaviour, and the default.
    case modifierKeys
    /// No keys: drag with the middle button. Where the drag starts on the
    /// window decides between moving and resizing (`WindowGrip.pick`).
    case middleButton
    /// No keys, any mouse: press the right button, hold it still for
    /// `MouseFallback.holdDelay`, then drag. Where the hold was decides
    /// between moving and resizing (`WindowGrip.pick`). A shorter press is
    /// an ordinary right-click.
    case rightHold

    /// The modifier keys are what arm the mouse.
    var usesKeys: Bool { self == .modifierKeys }
}

/// Decides what a stream of mouse button events means while the mouse
/// fallback is on: which events belong to Origami, and what they do to the
/// window.
///
/// With the modifier keys held, dragging with the left button moves the
/// window under the pointer and dragging with the right button resizes it
/// from the corner nearest to where the drag started. Without keys, the
/// middle button drags at once, and the right button only after it has been
/// held still (`holdFirst`); both move or resize depending on where on the
/// window the press was (`WindowGrip.pick`).
///
/// The rules about which events are swallowed matter as much as the maths,
/// because a swallowed event never reaches the app under the pointer:
///
///  * Nothing is swallowed unless a press arrives while armed and over a
///    window Origami may touch. Every other event passes through untouched.
///  * Once a press has been taken, the drags and the release of that same
///    button are taken too, so the app never sees half a click. That holds
///    even if the modifier keys are let go in the middle of the drag.
///  * A press and release with no drag in between was a click, not a drag.
///    It is handed back (`Effect.click`) so it can be delivered after all.
///  * A press that turns out not to be Origami's before it has done
///    anything (a press that has to be held moved too soon, or a scroll
///    came first) is handed back (`Effect.press`), and the rest of that
///    button's events pass through.
///  * Scrolling never moves or resizes anything: only drags do.
///  * The other mouse button is never touched while one is in use.
///
/// Pure state machine: no events, no clocks, no globals. The hold is timed
/// by the caller, which reports it with `.holdElapsed`.
struct MouseFallback {
    enum Button: Equatable {
        case left, right, middle
    }

    /// Positions are in Accessibility coordinates.
    enum Input: Equatable {
        case down(Button, at: CGPoint)
        case dragged(Button, to: CGPoint)
        case up(Button)
        /// `holdDelay` has passed since the press numbered `press`.
        case holdElapsed(press: Int)
        /// The scroll wheel or the mouse's touch surface scrolled.
        case scrolled

        var button: Button? {
            switch self {
            case .down(let button, _), .dragged(let button, _), .up(let button): return button
            case .holdElapsed, .scrolled: return nil
            }
        }
    }

    enum Effect: Equatable {
        /// A gesture started on the window under `at`.
        case began(GestureKind, at: CGPoint)
        case changed(GestureUpdate)
        case ended
        /// The press was not a drag after all. Deliver an ordinary click.
        case click(Button, at: CGPoint)
        /// The press was not Origami's after all. Deliver the press alone;
        /// the rest of the button's events go through by themselves.
        case press(Button, at: CGPoint)
    }

    struct Result: Equatable {
        /// Keep this event from the app under the pointer.
        var consume = false
        var effects: [Effect] = []
    }

    /// How far the pointer must travel with the button down before the press
    /// counts as a drag, or, for a press that has to be held, before it is
    /// given up.
    static let dragSlop: CGFloat = 3

    /// How long the right button has to be held still, in the no-keys right
    /// button mode, before a drag moves the window. Shorter presses are
    /// right-clicks; this is about twice a quick click.
    static let holdDelay: TimeInterval = 0.35

    private enum State: Equatable {
        case idle
        /// Button down, waiting for the hold to elapse.
        case holding(Button, origin: CGPoint, grip: WindowGrip)
        /// Button down, not yet dragged.
        case pressed(Button, origin: CGPoint, grip: WindowGrip)
        case dragging(Button, last: CGPoint, grip: WindowGrip)
        /// The gesture is over but the button is still down. Its remaining
        /// events are swallowed.
        case draining(Button)
    }

    private var state = State.idle

    /// Numbers the presses taken, so a late `.holdElapsed` for an earlier
    /// one is ignored.
    private(set) var pressNumber = 0

    init() {}

    /// A button press has been taken and not yet released.
    var ownsButton: Bool { state != .idle }

    /// A window is being moved or resized.
    var isDragging: Bool {
        if case .dragging = state { return true }
        return false
    }

    /// Waiting to see whether a press is held long enough.
    var isHolding: Bool {
        if case .holding = state { return true }
        return false
    }

    /// - Parameters:
    ///   - armed: Origami may take this press: the modifier keys are held,
    ///     or the button is the one a no-keys mode uses. Only consulted for
    ///     a press.
    ///   - holdFirst: the press has to be held still for `holdDelay` before
    ///     it is Origami's. Only consulted for a press.
    ///   - target: the frame of the window under a point, or `nil` when
    ///     there is nothing there Origami may touch. Only called for a press
    ///     while armed.
    mutating func handle(_ input: Input,
                         armed: Bool,
                         holdFirst: Bool = false,
                         target: (CGPoint) -> CGRect?) -> Result {
        switch input {
        case .down(let button, let point):
            var result = Result()
            if owned == button {
                // The release went missing. Close the old press first.
                result.effects = reset()
            }
            guard state == .idle, armed, let frame = target(point) else { return result }
            pressNumber += 1
            if holdFirst {
                state = .holding(button, origin: point, grip: WindowGrip.pick(at: point, in: frame))
            } else {
                state = .pressed(button, origin: point, grip: MouseFallback.grip(for: button, at: point, in: frame))
            }
            result.consume = true
            return result

        case .dragged(let button, let point):
            guard owned == button else { return Result() }
            switch state {
            case .holding(_, let origin, _):
                guard MouseFallback.distance(origin, point) >= MouseFallback.dragSlop else {
                    return Result(consume: true)
                }
                // Moved before the hold was up: an ordinary right-drag. The
                // app gets the press now and everything after it; this one
                // event is kept so the press reaches the app first.
                state = .idle
                return Result(consume: true, effects: [.press(button, at: origin)])
            case .pressed(_, let origin, let grip):
                guard MouseFallback.distance(origin, point) >= MouseFallback.dragSlop else {
                    return Result(consume: true)
                }
                state = .dragging(button, last: point, grip: grip)
                let update = grip.update(dx: point.x - origin.x, dy: point.y - origin.y)
                return Result(consume: true, effects: [.began(grip.gesture, at: origin), .changed(update)])
            case .dragging(_, let last, let grip):
                state = .dragging(button, last: point, grip: grip)
                let update = grip.update(dx: point.x - last.x, dy: point.y - last.y)
                return Result(consume: true, effects: update.delta.isZero ? [] : [.changed(update)])
            case .draining, .idle:
                return Result(consume: true)
            }

        case .up(let button):
            guard owned == button else { return Result() }
            defer { state = .idle }
            switch state {
            case .holding(_, let origin, _), .pressed(_, let origin, _):
                return Result(consume: true, effects: [.click(button, at: origin)])
            case .dragging:
                return Result(consume: true, effects: [.ended])
            case .draining, .idle:
                return Result(consume: true)
            }

        case .holdElapsed(let press):
            guard press == pressNumber, case .holding(let button, let origin, let grip) = state else { return Result() }
            // Held still long enough: the window is Origami's from here,
            // and letting go without a drag does nothing at all.
            state = .dragging(button, last: origin, grip: grip)
            return Result(effects: [.began(grip.gesture, at: origin)])

        case .scrolled:
            // A scroll is never a drag. Before a press has done anything it
            // means the press was not for Origami: hand it back. Once a
            // window is held, scrolling changes nothing.
            switch state {
            case .holding(let button, let origin, _), .pressed(let button, let origin, _):
                state = .idle
                return Result(effects: [.press(button, at: origin)])
            case .dragging, .draining, .idle:
                return Result()
            }
        }
    }

    /// The modifier keys were released, or Origami was paused, with a button
    /// still down. Ends the gesture; the rest of that button's events are
    /// still swallowed.
    mutating func disarm() -> [Effect] {
        switch state {
        case .holding(let button, _, _), .pressed(let button, _, _):
            state = .draining(button)
            return []
        case .dragging(let button, _, _):
            state = .draining(button)
            return [.ended]
        case .draining, .idle:
            return []
        }
    }

    /// Forget everything, for when events may have been missed.
    mutating func reset() -> [Effect] {
        let wasDragging = isDragging
        state = .idle
        return wasDragging ? [.ended] : []
    }

    // MARK: - Private

    private var owned: Button? {
        switch state {
        case .idle: return nil
        case .holding(let button, _, _), .pressed(let button, _, _), .dragging(let button, _, _), .draining(let button):
            return button
        }
    }

    /// What a drag with `button` does when it does not have to be held
    /// first: the left button moves, the right button resizes from the
    /// nearest corner, the middle button depends on where it is pressed.
    private static func grip(for button: Button, at point: CGPoint, in frame: CGRect) -> WindowGrip {
        switch button {
        case .left: return .move
        case .right: return .resize(ResizeHandle(ResizeCorner.nearest(to: point, in: frame)))
        case .middle: return WindowGrip.pick(at: point, in: frame)
        }
    }

    private static func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(b.x - a.x, b.y - a.y)
    }
}
