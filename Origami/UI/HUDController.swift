// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import Combine
import SwiftUI

/// What the capsule currently says.
final class HUDModel: ObservableObject {
    @Published var symbolName = "arrow.up.and.down.and.arrow.left.and.right"
    @Published var text = ""
    @Published var isVisible = false
}

/// A panel that can never take focus or clicks.
final class HUDPanel: NSPanel {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

struct HUDCapsuleView: View {
    @ObservedObject var model: HUDModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: model.symbolName)
                .symbolRenderingMode(.hierarchical)
            Text(verbatim: model.text)
        }
        .font(.callout.weight(.medium).monospacedDigit())
        .foregroundColor(.primary)
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background {
            if reduceTransparency {
                Capsule().fill(Color(nsColor: .windowBackgroundColor))
            } else {
                Capsule().fill(.ultraThinMaterial)
            }
        }
        .overlay(Capsule().strokeBorder(origamiSeparator(contrast), lineWidth: contrast == .increased ? 1 : 0.5))
        .fixedSize()
        .opacity(model.isVisible ? 1 : 0)
        .scaleEffect(model.isVisible || reduceMotion ? 1 : 0.94)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // The menu and Settings carry the same state; speaking this on every
        // gesture would only interrupt.
        .accessibilityHidden(true)
    }
}

/// The small label that follows the window being moved or resized, and the
/// translucent preview of where it would snap. Purely visual: both panels
/// ignore the mouse and never become key.
final class HUDController {
    private static let panelSize = NSSize(width: 320, height: 48)

    private let env: UIEnvironment
    private let model = HUDModel()
    private var cancellables = Set<AnyCancellable>()
    private var hideWork: DispatchWorkItem?
    private var orderOutWork: DispatchWorkItem?
    /// The panels are only built the first time there is something to show.
    private var panelsLoaded = false

    private lazy var labelPanel: HUDPanel = {
        let panel = HUDController.makePanel(size: HUDController.panelSize)
        panel.contentView = NSHostingView(rootView: HUDCapsuleView(model: model))
        return panel
    }()

    private lazy var snapView: NSView = {
        let view = NSView(frame: NSRect(x: 0, y: 0, width: 100, height: 100))
        view.wantsLayer = true
        view.layer?.cornerRadius = 10
        view.layer?.borderWidth = 2
        return view
    }()

    private lazy var snapPanel: HUDPanel = {
        let panel = HUDController.makePanel(size: NSSize(width: 100, height: 100))
        panel.contentView = snapView
        return panel
    }()

    init(env: UIEnvironment) {
        self.env = env

        Publishers.CombineLatest4(env.state.$activeGesture,
                                  env.state.$targetFrame,
                                  env.state.$pendingSnap,
                                  env.settings.$showHUD)
            .sink { [weak self] gesture, frame, snap, enabled in
                self?.update(gesture: gesture, axFrame: frame, snap: snap, enabled: enabled)
            }
            .store(in: &cancellables)
    }

    // MARK: Panels

    private static func makePanel(size: NSSize) -> HUDPanel {
        let panel = HUDPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true
        )
        panel.isOpaque = false
        panel.backgroundColor = NSColor.clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        panel.hidesOnDeactivate = false
        panel.isReleasedWhenClosed = false
        panel.isExcludedFromWindowsMenu = true
        panel.animationBehavior = .none
        return panel
    }

    // MARK: Updates

    private func update(gesture: GestureKind?, axFrame: CGRect?, snap: SnapTarget?, enabled: Bool) {
        guard enabled, let gesture, let axFrame, !axFrame.isEmpty else {
            hide(immediately: !enabled)
            return
        }

        panelsLoaded = true
        hideWork?.cancel()
        hideWork = nil
        orderOutWork?.cancel()
        orderOutWork = nil

        let frame = HUDController.appKitRect(fromAX: axFrame)
        let screen = HUDController.screen(containing: frame)

        // Label. Text and position change without animation so nothing lags
        // behind the window.
        switch gesture {
        case .move:
            model.symbolName = "arrow.up.and.down.and.arrow.left.and.right"
            model.text = String(localized: "Move")
        case .resize:
            model.symbolName = "arrow.up.left.and.arrow.down.right"
            model.text = "\(Int(axFrame.width.rounded())) × \(Int(axFrame.height.rounded()))"
        }

        let size = HUDController.panelSize
        var origin = NSPoint(x: frame.midX - size.width / 2, y: frame.minY + 16 - 5)
        if let visible = screen?.visibleFrame {
            origin.x = min(max(origin.x, visible.minX + 8), max(visible.minX + 8, visible.maxX - size.width - 8))
            origin.y = min(max(origin.y, visible.minY + 8), max(visible.minY + 8, visible.maxY - size.height - 8))
        }
        labelPanel.setFrame(NSRect(origin: origin, size: size), display: false)
        if !labelPanel.isVisible {
            labelPanel.orderFrontRegardless()
        }
        if !model.isVisible {
            withAnimation(OrigamiMotion.pick(OrigamiMotion.snappy, reduceMotion: OrigamiMotion.systemReduceMotion)) {
                model.isVisible = true
            }
        }

        // Snap preview.
        if let snap, let screen {
            let visibleAX = HUDController.axRect(fromAppKit: screen.visibleFrame)
            // The same fit the window mover applies on release, so the
            // preview shows where the window will really land.
            let landing = StageManagerState.current().fit(snap.frame(in: visibleAX), in: visibleAX)
            let target = HUDController.appKitRect(fromAX: landing)
            showSnapPreview(target.insetBy(dx: 6, dy: 6))
        } else {
            snapPanel.orderOut(nil)
        }
    }

    private func showSnapPreview(_ rect: NSRect) {
        guard rect.width > 0, rect.height > 0 else {
            snapPanel.orderOut(nil)
            return
        }
        let accent = NSColor.controlAccentColor
        let reduceTransparency = NSWorkspace.shared.accessibilityDisplayShouldReduceTransparency
        snapView.layer?.backgroundColor = accent.withAlphaComponent(reduceTransparency ? 0.35 : 0.18).cgColor
        snapView.layer?.borderColor = accent.withAlphaComponent(reduceTransparency ? 1.0 : 0.6).cgColor
        snapPanel.setFrame(rect, display: true)
        if !snapPanel.isVisible {
            // Under the label, above ordinary windows.
            snapPanel.orderFrontRegardless()
            if labelPanel.isVisible {
                labelPanel.orderFrontRegardless()
            }
        }
    }

    /// The label lingers for 0.4 s after the gesture ends, then fades.
    private func hide(immediately: Bool) {
        guard panelsLoaded else { return }
        snapPanel.orderOut(nil)
        guard labelPanel.isVisible || model.isVisible else { return }

        if immediately {
            hideWork?.cancel()
            hideWork = nil
            orderOutWork?.cancel()
            orderOutWork = nil
            model.isVisible = false
            labelPanel.orderOut(nil)
            return
        }
        guard hideWork == nil, orderOutWork == nil else { return }

        let fade = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.hideWork = nil
            withAnimation(OrigamiMotion.fade) {
                self.model.isVisible = false
            }
            let out = DispatchWorkItem { [weak self] in
                guard let self else { return }
                self.orderOutWork = nil
                self.labelPanel.orderOut(nil)
            }
            self.orderOutWork = out
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: out)
        }
        hideWork = fade
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: fade)
    }

    // MARK: Coordinates

    /// Height of the primary screen, whose top-left corner is the origin of
    /// the Accessibility coordinate space.
    private static var primaryScreenHeight: CGFloat {
        NSScreen.screens.first?.frame.height ?? 0
    }

    /// Accessibility coordinates (top-left origin, y down) to AppKit screen
    /// coordinates (bottom-left origin, y up).
    static func appKitRect(fromAX rect: CGRect) -> NSRect {
        NSRect(x: rect.minX,
               y: primaryScreenHeight - rect.maxY,
               width: rect.width,
               height: rect.height)
    }

    static func axRect(fromAppKit rect: NSRect) -> CGRect {
        CGRect(x: rect.minX,
               y: primaryScreenHeight - rect.maxY,
               width: rect.width,
               height: rect.height)
    }

    private static func screen(containing rect: NSRect) -> NSScreen? {
        let centre = NSPoint(x: rect.midX, y: rect.midY)
        if let hit = NSScreen.screens.first(where: { $0.frame.contains(centre) }) {
            return hit
        }
        // Mostly off-screen: take the screen it overlaps most.
        var best: NSScreen?
        var bestArea: CGFloat = 0
        for candidate in NSScreen.screens {
            let overlap = candidate.frame.intersection(rect)
            let area = overlap.isNull ? 0 : overlap.width * overlap.height
            if area > bestArea {
                bestArea = area
                best = candidate
            }
        }
        return best ?? NSScreen.main ?? NSScreen.screens.first
    }
}
