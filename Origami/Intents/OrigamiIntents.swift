// SPDX-License-Identifier: GPL-3.0-or-later
//
// Actions for the Shortcuts app, Spotlight and Focus automations.
//
// Each one runs in the background inside the running app (the system starts
// Origami first if it is not running) and goes through `OrigamiControl`.
// None of them opens a window or brings Origami to the front.

import AppIntents
import Foundation

@available(macOS 13.0, *)
extension OrigamiStatus: AppEnum {
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Origami Status"

    static var caseDisplayRepresentations: [OrigamiStatus: DisplayRepresentation] = [
        .active: "On",
        .paused: "Paused",
        .needsAccess: "Accessibility access needed",
    ]

    /// A sentence for the result of "Get Origami Status".
    var spokenSummary: LocalizedStringResource {
        switch self {
        case .active: return "Origami is on."
        case .paused: return "Origami is paused."
        case .needsAccess: return "Origami needs Accessibility access."
        }
    }
}

@available(macOS 13.0, *)
struct PauseOrigamiIntent: AppIntent {
    static let title: LocalizedStringResource = "Pause Origami"
    static let description: IntentDescription? = IntentDescription("Stops Origami responding to gestures until it is resumed.")
    /// Runs in the background. Origami is never brought to the front.
    static let openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<OrigamiStatus> {
        .result(value: OrigamiControl.shared.setPaused(true))
    }
}

@available(macOS 13.0, *)
struct ResumeOrigamiIntent: AppIntent {
    static let title: LocalizedStringResource = "Resume Origami"
    static let description: IntentDescription? = IntentDescription("Lets Origami respond to gestures again.")
    static let openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<OrigamiStatus> {
        .result(value: OrigamiControl.shared.setPaused(false))
    }
}

@available(macOS 13.0, *)
struct ToggleOrigamiIntent: AppIntent {
    static let title: LocalizedStringResource = "Toggle Origami"
    static let description: IntentDescription? = IntentDescription("Pauses Origami if it is on, and resumes it if it is paused.")
    static let openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<OrigamiStatus> {
        .result(value: OrigamiControl.shared.togglePaused())
    }
}

@available(macOS 13.0, *)
struct GetOrigamiStatusIntent: AppIntent {
    static let title: LocalizedStringResource = "Get Origami Status"
    static let description: IntentDescription? = IntentDescription("Tells you whether Origami is on, paused, or waiting for Accessibility access.")
    static let openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<OrigamiStatus> & ProvidesDialog {
        let status = OrigamiControl.shared.status
        return .result(value: status, dialog: IntentDialog(status.spokenSummary))
    }
}
