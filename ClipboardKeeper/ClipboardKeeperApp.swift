import SwiftUI

@main
struct ClipboardKeeperApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // The menu bar UI is driven by `AppDelegate` (NSStatusItem + NSPopover)
        // so the global shortcut can toggle it programmatically. This scene only
        // hosts the Preferences window (Cmd+,).
        Settings {
            SettingsView()
        }
        .modelContainer(PersistenceController.container)
    }
}
