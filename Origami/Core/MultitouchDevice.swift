// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation

/// What kind of multitouch surface a MultitouchSupport device is.
///
/// The framework lists every multitouch surface attached to the Mac, and a
/// Magic Mouse has one too: its top shell, which reports touches while the
/// hand rests on it and while it scrolls. Those touches must never arm or
/// drive a trackpad gesture, so only trackpads are listened to.
enum MultitouchDeviceKind: Equatable {
    case trackpad
    case mouse

    /// The family IDs MultitouchSupport gives the Magic Mouse models (112
    /// for the first two, 113 for the USB-C one). The block up to 127 is
    /// kept for mice; built-in trackpads use the 90s to 111 and Magic
    /// Trackpads 128 and up.
    static let mouseFamilies: ClosedRange<Int32> = 112...127

    /// - Parameter familyID: from `MTDeviceGetFamilyID`, or `nil` when it
    ///   could not be read. A device that cannot be told apart is taken for
    ///   a trackpad, as before the check existed: every other surface the
    ///   framework reports is one.
    static func classify(familyID: Int32?) -> MultitouchDeviceKind {
        guard let familyID else { return .trackpad }
        return mouseFamilies.contains(familyID) ? .mouse : .trackpad
    }
}
