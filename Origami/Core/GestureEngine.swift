// SPDX-License-Identifier: GPL-3.0-or-later

import CoreGraphics
import Foundation

/// Turns a stream of raw trackpad frames into window deltas.
///
/// One finger moves the window. Two fingers resize it: the window's left and
/// right edges follow the leftmost and rightmost finger, its top and bottom
/// edges follow the highest and lowest finger, so all four edges can move at
/// once and independently. Two fingers travelling together therefore move the
/// window without resizing it.
///
/// The engine is a pure value type: no AppKit, no clocks, no globals. Feed it
/// frames, apply what it returns.
struct GestureEngine {
    struct Configuration: Equatable {
        /// Screen points of window travel per millimetre of finger travel at
        /// sensitivity 1.
        var pointsPerMillimetre: CGFloat = 14
        var moveSensitivity: CGFloat = 1
        var resizeSensitivity: CGFloat = 1
        /// Touches lighter than this are treated as hovering and ignored.
        var minimumTouchSize: CGFloat = 0.05
        /// A finger that appears to jump further than this fraction of the
        /// surface between two frames is a tracking glitch, not a gesture.
        var maximumNormalizedStep: CGFloat = 0.25
        /// Keep width:height constant while resizing.
        var lockAspectRatio = false
        /// Width divided by height of the window being resized. Only used
        /// when `lockAspectRatio` is on.
        var aspectRatio: CGFloat = 1
    }

    var configuration: Configuration

    private var previous: [TouchPoint] = []
    /// Sub-point remainders carried between frames so slow, precise motion is
    /// not rounded away.
    private var carry = WindowDelta()

    init(configuration: Configuration = Configuration()) {
        self.configuration = configuration
    }

    /// Forget the current fingers. Call when the modifier keys are released.
    mutating func reset() {
        previous = []
        carry = .zero
    }

    /// Returns the change to apply for this frame, or `nil` when there is
    /// nothing to do (no fingers, too many fingers, fingers just landed).
    mutating func process(_ frame: TouchFrame) -> GestureUpdate? {
        let touches = frame.touches
            .filter { $0.size >= configuration.minimumTouchSize }
            .sorted { $0.id < $1.id }

        defer { previous = touches }

        guard touches.count == 1 || touches.count == 2 else {
            carry = .zero
            return nil
        }
        // A finger landing or lifting changes which finger is which. Start a
        // fresh baseline instead of interpreting the change as motion.
        guard touches.map(\.id) == previous.map(\.id) else {
            carry = .zero
            return nil
        }
        for (now, before) in zip(touches, previous) {
            if abs(now.position.x - before.position.x) > configuration.maximumNormalizedStep
                || abs(now.position.y - before.position.y) > configuration.maximumNormalizedStep {
                carry = .zero
                return nil
            }
        }

        let kind: GestureKind = touches.count == 1 ? .move : .resize
        let raw = kind == .move
            ? moveDelta(now: touches[0], before: previous[0], surface: frame.surfaceSize)
            : resizeDelta(now: touches, before: previous, surface: frame.surfaceSize)

        let delta = wholePoints(of: raw)
        return delta.isZero ? nil : GestureUpdate(kind: kind, delta: delta)
    }

    // MARK: - Maths

    private func moveDelta(now: TouchPoint, before: TouchPoint, surface: CGSize) -> WindowDelta {
        let gain = configuration.pointsPerMillimetre * configuration.moveSensitivity
        return WindowDelta(
            dx: (now.position.x - before.position.x) * surface.width * gain,
            // Trackpad y grows upward, screen y grows downward.
            dy: -(now.position.y - before.position.y) * surface.height * gain
        )
    }

    private func resizeDelta(now: [TouchPoint], before: [TouchPoint], surface: CGSize) -> WindowDelta {
        let gain = configuration.pointsPerMillimetre * configuration.resizeSensitivity
        let a = Box(now), b = Box(before)

        let left = (a.minX - b.minX) * surface.width * gain
        let right = (a.maxX - b.maxX) * surface.width * gain
        let top = -(a.maxY - b.maxY) * surface.height * gain
        let bottom = -(a.minY - b.minY) * surface.height * gain

        var delta = WindowDelta(dx: left, dy: top, dw: right - left, dh: bottom - top)

        if configuration.lockAspectRatio, configuration.aspectRatio > 0 {
            // Let the dominant axis lead and derive the other from it, growing
            // or shrinking around the window's centre on the derived axis.
            let ratio = configuration.aspectRatio
            if abs(delta.dw) >= abs(delta.dh * ratio) {
                let dh = delta.dw / ratio
                delta.dy += (delta.dh - dh) / 2
                delta.dh = dh
            } else {
                let dw = delta.dh * ratio
                delta.dx += (delta.dw - dw) / 2
                delta.dw = dw
            }
        }
        return delta
    }

    private mutating func wholePoints(of raw: WindowDelta) -> WindowDelta {
        func split(_ value: CGFloat, _ remainder: inout CGFloat) -> CGFloat {
            let total = value + remainder
            let whole = total.rounded()
            remainder = total - whole
            return whole
        }
        return WindowDelta(dx: split(raw.dx, &carry.dx),
                           dy: split(raw.dy, &carry.dy),
                           dw: split(raw.dw, &carry.dw),
                           dh: split(raw.dh, &carry.dh))
    }

    private struct Box {
        let minX, maxX, minY, maxY: CGFloat
        init(_ touches: [TouchPoint]) {
            let xs = touches.map(\.position.x), ys = touches.map(\.position.y)
            minX = xs.min() ?? 0
            maxX = xs.max() ?? 0
            minY = ys.min() ?? 0
            maxY = ys.max() ?? 0
        }
    }
}

/// Decides which snap zone, if any, a pointer position falls in.
enum SnapDetector {
    /// - Parameters:
    ///   - point: location in the same coordinate space as `screenFrame`.
    ///   - screenFrame: the full frame of the screen the point is on,
    ///     top-left origin.
    ///   - margin: how close to an edge counts as "against" it.
    static func target(for point: CGPoint, in screenFrame: CGRect, margin: CGFloat = 12) -> SnapTarget? {
        let nearLeft = point.x <= screenFrame.minX + margin
        let nearRight = point.x >= screenFrame.maxX - margin
        let nearTop = point.y <= screenFrame.minY + margin
        let nearBottom = point.y >= screenFrame.maxY - margin
        // Corners win over edges; a generous corner reach makes them easy to hit.
        let corner = margin * 8
        let inTopBand = point.y <= screenFrame.minY + corner
        let inBottomBand = point.y >= screenFrame.maxY - corner
        let inLeftBand = point.x <= screenFrame.minX + corner
        let inRightBand = point.x >= screenFrame.maxX - corner

        if (nearLeft && inTopBand) || (nearTop && inLeftBand) { return .topLeft }
        if (nearRight && inTopBand) || (nearTop && inRightBand) { return .topRight }
        if (nearLeft && inBottomBand) || (nearBottom && inLeftBand) { return .bottomLeft }
        if (nearRight && inBottomBand) || (nearBottom && inRightBand) { return .bottomRight }
        if nearLeft { return .leftHalf }
        if nearRight { return .rightHalf }
        if nearTop { return .maximize }
        if nearBottom { return nil }
        return nil
    }
}
