// SPDX-License-Identifier: GPL-3.0-or-later

import CoreGraphics
import Foundation
#if canImport(AppKit)
import AppKit
import ApplicationServices
#endif

/// A quick answer to "is there a window here that Origami may touch, and
/// where is it?", from the window server's own list.
///
/// The mouse fallback asks this for a button press, on the thread that
/// delivers mouse events to the whole system, so it must not wait on another
/// app the way an Accessibility hit test does. The answer decides whether
/// the press is taken; the window itself is still found through
/// Accessibility when the gesture begins.
enum WindowProbe {
    /// One window as the window server describes it.
    struct Entry: Equatable {
        /// Global display coordinates, origin top-left: the same space as
        /// Accessibility frames.
        var bounds: CGRect
        /// Zero for ordinary windows. The menu bar, the Dock, overlays and
        /// Origami's own indicator sit on other layers.
        var layer: Int
        var pid: Int32
        var alpha: CGFloat = 1
    }

    /// The frame of the frontmost ordinary window under `point`.
    ///
    /// Only ordinary windows are looked at: system furniture and overlays on
    /// other layers are often transparent and screen-sized, and say nothing
    /// about what is under the pointer. Returns `nil` when the frontmost
    /// ordinary window is one of Origami's own or belongs to an app that
    /// `isExcluded`, and when there is no window at all.
    ///
    /// - Parameter entries: front to back, as the window server lists them.
    static func target(at point: CGPoint,
                       in entries: [Entry],
                       ownPID: Int32,
                       isExcluded: (Int32) -> Bool) -> CGRect? {
        for entry in entries where entry.layer == 0 && entry.alpha > 0 && entry.bounds.contains(point) {
            if entry.pid == ownPID || isExcluded(entry.pid) { return nil }
            return entry.bounds
        }
        return nil
    }

    /// A window that covers a whole display, menu bar included: a
    /// full-screen window, as far as the window list can tell.
    static func coversWholeDisplay(_ bounds: CGRect, displays: [CGRect]) -> Bool {
        displays.contains { display in
            bounds.contains(display.insetBy(dx: 1, dy: 1))
        }
    }

    /// Whether a window is in macOS full screen.
    ///
    /// A full-screen window always covers its display, but so does a zoomed
    /// window on a display whose menu bar and Dock hide themselves, so
    /// covering the display only raises the question. The window's own
    /// answer (`AXFullScreen`) settles it; when that cannot be read, the
    /// geometry is all there is to go by.
    ///
    /// - Parameters:
    ///   - coversDisplay: `coversWholeDisplay` for the window.
    ///   - fullScreenAttribute: the window's `AXFullScreen`, or `nil` when
    ///     it could not be read. Only asked for when `coversDisplay`.
    static func isFullScreen(coversDisplay: Bool, fullScreenAttribute: () -> Bool?) -> Bool {
        guard coversDisplay else { return false }
        return fullScreenAttribute() ?? true
    }
}

#if canImport(AppKit)
extension WindowProbe {
    /// The windows on screen right now, front to back. Safe from any thread.
    static func onScreenEntries() -> [Entry] {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let list = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            return []
        }
        return list.compactMap { info in
            guard let boundsValue = info[kCGWindowBounds as String] as? NSDictionary,
                  let bounds = CGRect(dictionaryRepresentation: boundsValue as CFDictionary),
                  let pid = info[kCGWindowOwnerPID as String] as? NSNumber else { return nil }
            let layer = (info[kCGWindowLayer as String] as? NSNumber)?.intValue ?? 0
            let alpha = (info[kCGWindowAlpha as String] as? NSNumber)?.doubleValue ?? 1
            return Entry(bounds: bounds, layer: layer, pid: pid.int32Value, alpha: CGFloat(alpha))
        }
    }

    /// Whether `bounds` (Accessibility coordinates) covers a whole display.
    /// Safe from any thread.
    static func coversWholeDisplay(_ bounds: CGRect) -> Bool {
        var count: UInt32 = 0
        guard CGGetActiveDisplayList(0, nil, &count) == .success, count > 0 else { return false }
        var ids = [CGDirectDisplayID](repeating: 0, count: Int(count))
        guard CGGetActiveDisplayList(count, &ids, &count) == .success else { return false }
        return coversWholeDisplay(bounds, displays: ids.prefix(Int(count)).map { CGDisplayBounds($0) })
    }

    /// Whether the window at `bounds` (Accessibility coordinates, as
    /// `target` returned them) is in macOS full screen. Only a window that
    /// covers a display is asked, with a short timeout. Safe from any
    /// thread.
    static func isFullScreen(_ bounds: CGRect) -> Bool {
        isFullScreen(coversDisplay: coversWholeDisplay(bounds)) {
            fullScreenAttribute(ofWindowAt: bounds)
        }
    }

    /// `AXFullScreen` of the frontmost ordinary window with these bounds,
    /// or `nil` when it cannot be read.
    private static func fullScreenAttribute(ofWindowAt bounds: CGRect) -> Bool? {
        guard let entry = onScreenEntries().first(where: { $0.layer == 0 && $0.bounds == bounds }) else {
            return nil
        }
        let application = AXUIElementCreateApplication(entry.pid)
        // On the thread that delivers mouse events: never wait long.
        AXUIElementSetMessagingTimeout(application, 0.1)
        for window in AX.elements(application, kAXWindowsAttribute) {
            guard let origin = AX.point(window, kAXPositionAttribute),
                  let size = AX.size(window, kAXSizeAttribute) else { continue }
            let frame = CGRect(origin: origin, size: size)
            guard abs(frame.minX - bounds.minX) <= 2, abs(frame.minY - bounds.minY) <= 2,
                  abs(frame.width - bounds.width) <= 2, abs(frame.height - bounds.height) <= 2 else { continue }
            return AX.bool(window, AXWindow.fullScreenAttribute)
        }
        return nil
    }

    /// The frame of the window under `point` (Accessibility coordinates)
    /// that a gesture would act on, or `nil`. Safe from any thread.
    static func target(at point: CGPoint, excluding excludedBundleIDs: Set<String>) -> CGRect? {
        target(at: point,
               in: onScreenEntries(),
               ownPID: ProcessInfo.processInfo.processIdentifier,
               isExcluded: { pid in
                   guard let bundleID = NSRunningApplication(processIdentifier: pid)?.bundleIdentifier else {
                       return false
                   }
                   return AXWindow.systemBundleIDs.contains(bundleID) || excludedBundleIDs.contains(bundleID)
               })
    }
}
#endif
