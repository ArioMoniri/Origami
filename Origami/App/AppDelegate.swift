// SPDX-License-Identifier: GPL-3.0-or-later

import AppKit
import Combine
import Foundation

/// Builds the app and holds its long-lived objects.
///
/// Launch arguments, for screenshots and UI tests:
///
///     -OrigamiShowOnboarding YES   open the onboarding window
///     -OrigamiShowSettings YES     open Settings
///     -OrigamiDemo YES             after two seconds, play a scripted
///                                  gesture on the window under the pointer
@main
final class AppDelegate: NSObject, NSApplicationDelegate, AppActions {
    private enum LaunchArgument {
        static let showOnboarding = "OrigamiShowOnboarding"
        static let showSettings = "OrigamiShowSettings"
        static let demo = "OrigamiDemo"
        /// Set by "Restart Origami"; see `RelaunchPoint`.
        static let resume = RelaunchPoint.argumentName
    }

    /// There is no storyboard or nib, so nothing else would create the
    /// delegate. This replaces the default entry point.
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) {
            app.run()
        }
    }

    private let settings = AppSettings()
    private let state = AppState()
    private let permissions = PermissionManager()
    private let loginItem: LoginItemControlling = LoginItem.make()

    private var updater: UpdaterController?
    private var touchSource: MultitouchSource?
    private var modifierMonitor: ModifierMonitor?
    private var windowMover: WindowMover?
    private var coordinator: GestureCoordinator?
    private var mouseFallback: MouseFallbackController?
    private var demoSource: SyntheticTouchSource?

    private var statusMenu: StatusMenuController?
    private var hud: HUDController?
    private var onboarding: OnboardingWindowController?
    private var settingsWindow: SettingsWindowController?
    private var exactSizePanel: ExactSizePanelController?

    private var cancellables: Set<AnyCancellable> = []
    private var workspaceObserver: NSObjectProtocol?

    private lazy var environment: UIEnvironment = UIEnvironment(settings: settings,
                                                                state: state,
                                                                permissions: permissions,
                                                                loginItem: loginItem,
                                                                actions: self)

    // MARK: - NSApplicationDelegate

    func applicationDidFinishLaunching(_ notification: Notification) {
        updater = UpdaterController()
        // Lets Shortcuts actions reach this instance's settings.
        OrigamiControl.shared.attach(settings: settings, isTrusted: { [permissions] in permissions.isTrusted })

        permissions.$isTrusted
            .removeDuplicates()
            .sink { [weak self] trusted in
                self?.state.hasAccessibilityAccess = trusted
            }
            .store(in: &cancellables)
        permissions.startMonitoring()

        noteVersion()
        trackFrontmostApp()
        startGestures()

        statusMenu = StatusMenuController(env: environment)
        let hud = HUDController(env: environment)
        hud.onSizeClicked = { [weak self] anchor in
            self?.showExactSizePanel(near: anchor)
        }
        self.hud = hud

        let arguments = UserDefaults.standard
        if let point = RelaunchPoint(argument: arguments.string(forKey: LaunchArgument.resume)) {
            resume(at: point)
        } else if !settings.hasCompletedOnboarding || arguments.bool(forKey: LaunchArgument.showOnboarding) {
            showOnboarding()
        }
        if arguments.bool(forKey: LaunchArgument.showSettings) {
            showSettings()
        }
        if arguments.bool(forKey: LaunchArgument.demo) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
                self?.playDemo()
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Ends any gesture in progress, which also restores anything changed
        // on the target app for its duration.
        mouseFallback?.stop()
        coordinator?.stop()
        permissions.stopMonitoring()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        // Opening the app again from Finder is how a user with a hidden menu
        // bar icon finds their way back in.
        if !flag { showSettings() }
        return true
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    // MARK: - Setup

    private func startGestures() {
        let source = MultitouchSource()
        let modifiers = ModifierMonitor(combo: settings.modifiers)
        let mover = WindowMover()
        let coordinator = GestureCoordinator(source: source,
                                             settings: settings,
                                             state: state,
                                             permissions: permissions,
                                             modifiers: modifiers,
                                             mover: mover)
        coordinator.onScreenLayoutChange = { [weak mover] layout in
            mover?.screens = layout
        }
        source.onAvailabilityChange = { [weak self] available in
            self?.state.hasTrackpad = available
        }
        coordinator.start()
        state.hasTrackpad = source.isAvailable

        touchSource = source
        modifierMonitor = modifiers
        windowMover = mover
        self.coordinator = coordinator

        // Does nothing, and installs nothing, until the setting is on.
        let mouse = MouseFallbackController(settings: settings,
                                            state: state,
                                            permissions: permissions,
                                            sink: coordinator)
        mouse.start()
        mouseFallback = mouse
    }

    /// Flags the first launch of a new version so the menu can mention it
    /// once. A fresh install is not an update. The UI records the version as
    /// seen when it shows the note.
    private func noteVersion() {
        let current = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? ""
        guard !current.isEmpty else { return }
        if settings.lastSeenVersion.isEmpty {
            settings.lastSeenVersion = current
        } else if settings.lastSeenVersion != current {
            state.justUpdatedToVersion = current
        }
    }

    /// Remembers the app the user was last in, other than Origami, so the
    /// menu can offer to ignore it.
    private func trackFrontmostApp() {
        note(NSWorkspace.shared.frontmostApplication)
        workspaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.note(notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)
        }
    }

    private func note(_ app: NSRunningApplication?) {
        guard let app, let bundleID = app.bundleIdentifier else { return }
        guard bundleID != Bundle.main.bundleIdentifier,
              app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return }
        state.frontmostApp = (bundleID: bundleID,
                              name: app.localizedName ?? bundleID,
                              isRegular: app.activationPolicy == .regular,
                              pid: app.processIdentifier)
    }

    private func playDemo() {
        guard let coordinator, demoSource == nil else { return }
        let source = SyntheticTouchSource()
        source.onFrame = { [weak coordinator] frame in
            coordinator?.ingest(frame)
        }
        source.onArmedChange = { [weak self, weak coordinator] armed in
            coordinator?.setForcedArmed(armed)
            if !armed {
                DispatchQueue.main.async { self?.demoSource = nil }
            }
        }
        demoSource = source
        source.start()
    }

    // MARK: - AppActions

    func exactSizeTarget(completion: @escaping (ExactSizeTarget?) -> Void) {
        guard permissions.isTrusted, let mover = windowMover else {
            completion(nil)
            return
        }
        mover.exactSizeTarget(frontmostPID: state.frontmostApp?.pid,
                              excluding: Set(settings.excludedBundleIDs)) { frame, visible in
            DispatchQueue.main.async {
                completion(frame.map { ExactSizeTarget(frame: $0, visibleFrame: visible) })
            }
        }
    }

    func applyExactSize(_ size: CGSize, completion: @escaping (CGRect?) -> Void) {
        guard permissions.isTrusted, let mover = windowMover else {
            completion(nil)
            return
        }
        mover.setExactSize(size,
                           frontmostPID: state.frontmostApp?.pid,
                           excluding: Set(settings.excludedBundleIDs)) { [weak self] frame in
            DispatchQueue.main.async {
                // The indicator shows the size the app really accepted.
                if let frame { self?.hud?.confirmSize(of: frame) }
                completion(frame)
            }
        }
    }

    func showExactSizePanel(near anchor: CGRect?) {
        if exactSizePanel == nil {
            exactSizePanel = ExactSizePanelController(env: environment)
        }
        exactSizePanel?.show(near: anchor)
    }

    func showOnboarding() {
        if onboarding == nil { onboarding = OnboardingWindowController(env: environment) }
        onboarding?.show()
    }

    /// Opened by "Restart Origami": go back to where the user pressed it.
    private func resume(at point: RelaunchPoint) {
        switch point {
        case .settings:
            showSettings()
        case .onboarding, .onboardingFirstRun:
            let steps = OnboardingModel.steps(trusted: permissions.isTrusted,
                                              firstRun: point == .onboardingFirstRun,
                                              resuming: true)
            // Access is on and the walkthrough was already seen: nothing
            // to show, the menu bar icon says Origami is on.
            guard !steps.isEmpty else { return }
            if onboarding == nil { onboarding = OnboardingWindowController(env: environment) }
            onboarding?.show(resume: point)
        }
    }

    func showSettings() {
        settingsController().show()
    }

    func showAbout() {
        settingsController().showAbout()
    }

    func checkForUpdates() {
        updater?.checkForUpdates()
    }

    var canCheckForUpdates: Bool {
        updater?.canCheckForUpdates ?? false
    }

    var automaticallyChecksForUpdates: Bool {
        get { updater?.automaticallyChecksForUpdates ?? false }
        set { updater?.automaticallyChecksForUpdates = newValue }
    }

    func quit() {
        NSApp.terminate(nil)
    }

    private func settingsController() -> SettingsWindowController {
        if let settingsWindow { return settingsWindow }
        let controller = SettingsWindowController(env: environment)
        settingsWindow = controller
        return controller
    }
}
