import KeyboardShortcuts
import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @AppStorage("historyLimit") private var historyLimit = 200
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        Form {
            Section("Raccourci global") {
                KeyboardShortcuts.Recorder("Ouvrir ClipboardKeeper", name: .toggleClipboard)
            }

            Section("Historique") {
                Picker("Limite d'éléments", selection: $historyLimit) {
                    Text("50").tag(50)
                    Text("200").tag(200)
                    Text("1000").tag(1000)
                    Text("Illimité").tag(0)
                }
                Text("Les favoris ne sont jamais supprimés automatiquement.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Démarrage") {
                Toggle("Lancer au démarrage de session", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, isEnabled in
                        updateLoginItem(isEnabled)
                    }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 340)
    }

    private func updateLoginItem(_ isEnabled: Bool) {
        do {
            if isEnabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            launchAtLogin = SMAppService.mainApp.status == .enabled
        }
    }
}
