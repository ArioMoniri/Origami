// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import Combine
import SwiftUI

enum SettingsTab: Int, CaseIterable {
    case general
    case gestures
    case about

    var title: String {
        switch self {
        case .general: return String(localized: "General")
        case .gestures: return String(localized: "Gestures")
        case .about: return String(localized: "About")
        }
    }

    var symbolName: String {
        switch self {
        case .general: return "gearshape"
        case .gestures: return "hand.draw"
        case .about: return "info.circle"
        }
    }

    /// Whether General lists the Updates section. Set before the window is
    /// built; a build with no update feed (local or CI) has none.
    static var showsUpdates = false
    /// Accessibility access is off, so General's permission row carries its
    /// button and explanation. Kept current by `SettingsWindowController`.
    static var accessIsOff = false
    /// The row also shows the help offered after a long wait for access.
    static var showsAccessHelp = false

    /// Height of the General pane for what it currently shows, so the window
    /// fits its rows without scrolling.
    static func generalHeight(showsUpdates: Bool, accessIsOff: Bool, showsAccessHelp: Bool) -> CGFloat {
        var height: CGFloat = 348
        // The Updates section is only there when the updater is set up.
        if showsUpdates { height += 180 }
        if accessIsOff { height += 44 }
        if accessIsOff, showsAccessHelp { height += 62 }
        return height
    }

    /// Content size of the tab. Forms scroll if a translation runs longer.
    var contentSize: NSSize {
        switch self {
        case .general:
            return NSSize(width: 460,
                          height: SettingsTab.generalHeight(showsUpdates: SettingsTab.showsUpdates,
                                                            accessIsOff: SettingsTab.accessIsOff,
                                                            showsAccessHelp: SettingsTab.showsAccessHelp))
        case .gestures: return NSSize(width: 460, height: 700)
        case .about: return NSSize(width: 460, height: 330)
        }
    }
}

/// Toolbar-style tabs that resize the window to each pane, like a standard
/// macOS settings window.
final class SettingsTabViewController: NSTabViewController {
    override func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
        super.tabView(tabView, didSelect: tabViewItem)
        resizeWindow(animated: !OrigamiMotion.systemReduceMotion)
    }

    func resizeWindow(animated: Bool) {
        guard isViewLoaded, let window = view.window else { return }
        let index = selectedTabViewItemIndex
        guard let tab = SettingsTab(rawValue: index) else { return }
        window.title = tab.title

        let contentRect = NSRect(origin: .zero, size: tab.contentSize)
        var frame = window.frameRect(forContentRect: contentRect)
        let current = window.frame
        // Keep the title bar where it is; grow or shrink downwards.
        frame.origin.x = current.minX
        frame.origin.y = current.maxY - frame.height
        // A tall pane must not run under the Dock or off a small screen:
        // cap it to the space available (its form scrolls) and nudge it up.
        if let visible = (window.screen ?? NSScreen.main)?.visibleFrame {
            let margin: CGFloat = 12
            let maxHeight = visible.height - margin * 2
            if frame.height > maxHeight {
                frame.origin.y += frame.height - maxHeight
                frame.size.height = maxHeight
            }
            if frame.minY < visible.minY + margin {
                frame.origin.y = visible.minY + margin
            }
            if frame.maxY > visible.maxY {
                frame.origin.y = visible.maxY - frame.height
            }
        }
        if frame != current {
            window.setFrame(frame, display: true, animate: animated && window.isVisible)
        }
    }
}

final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let env: UIEnvironment
    private var window: OrigamiWindow?
    private var tabController: SettingsTabViewController?
    /// Owned here so the practice routing can be released when the window
    /// closes, even if SwiftUI never reports the pane as gone.
    private let testPad: PracticeModel
    private var cancellables = Set<AnyCancellable>()

    init(env: UIEnvironment) {
        self.env = env
        SettingsTab.showsUpdates = env.actions.canCheckForUpdates
        self.testPad = PracticeModel(state: env.state,
                                     defaultSize: CGSize(width: 96, height: 60),
                                     announces: false)
        super.init()
        notePermission(trusted: env.permissions.isTrusted, help: env.permissions.showsStaleEntryHelp)
        // General's permission row grows while access is off; the window
        // follows it.
        Publishers.CombineLatest(env.permissions.$isTrusted, env.permissions.$showsStaleEntryHelp)
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] trusted, help in
                guard let self else { return }
                self.notePermission(trusted: trusted, help: help)
                self.tabController?.resizeWindow(animated: !OrigamiMotion.systemReduceMotion)
            }
            .store(in: &cancellables)
    }

    private func notePermission(trusted: Bool, help: Bool) {
        SettingsTab.accessIsOff = !trusted
        SettingsTab.showsAccessHelp = help && !trusted
    }

    func show() {
        present(tab: nil)
    }

    /// Opens Settings on a specific tab. `showAbout()` uses this.
    func show(tab: SettingsTab) {
        present(tab: tab)
    }

    func showAbout() {
        present(tab: .about)
    }

    // MARK: NSWindowDelegate

    func windowWillClose(_ notification: Notification) {
        testPad.setPracticing(false)
        testPad.stop()
    }

    // MARK: Private

    private func present(tab: SettingsTab?) {
        let isNew = window == nil
        let target = window ?? makeWindow()
        if let tab, let tabController {
            tabController.selectedTabViewItemIndex = tab.rawValue
        }
        tabController?.resizeWindow(animated: false)
        // Stopped again in `windowWillClose`. It only receives gestures while
        // the pointer is over the pad.
        testPad.start()
        if isNew {
            target.center()
        }
        NSApp.activate(ignoringOtherApps: true)
        target.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> OrigamiWindow {
        let tabs = SettingsTabViewController()
        tabs.tabStyle = .toolbar

        for tab in SettingsTab.allCases {
            let controller: NSViewController
            switch tab {
            case .general:
                controller = NSHostingController(rootView: GeneralSettingsTab(env: env))
            case .gestures:
                controller = NSHostingController(rootView: GestureSettingsTab(env: env, testPad: testPad))
            case .about:
                controller = NSHostingController(rootView: AboutSettingsTab(env: env))
            }
            controller.title = tab.title
            controller.preferredContentSize = tab.contentSize
            let item = NSTabViewItem(viewController: controller)
            item.label = tab.title
            item.image = NSImage(systemSymbolName: tab.symbolName, accessibilityDescription: tab.title)
            tabs.addTabViewItem(item)
        }

        let created = OrigamiWindow(
            contentRect: NSRect(origin: .zero, size: SettingsTab.general.contentSize),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        created.closesOnEscape = false
        created.isReleasedWhenClosed = false
        created.toolbarStyle = .preference
        created.contentViewController = tabs
        created.title = SettingsTab.general.title
        created.delegate = self

        tabController = tabs
        window = created
        return created
    }
}
