import SwiftData
import SwiftUI

struct MenuBarContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openSettings) private var openSettings

    @State private var searchText = ""
    @State private var favoritesOnly = false
    @State private var toastMessage: String?

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
            ClipListView(searchText: searchText, favoritesOnly: favoritesOnly, onCopied: showToast)
            Divider()
            footer
        }
        .frame(width: 380, height: 520)
        .overlay(alignment: .bottom) { toast }
    }

    private var header: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "doc.on.clipboard.fill").foregroundStyle(.tint)
                Text("ClipboardKeeper").font(.headline)
                Spacer()
                Button(action: { openSettings() }) {
                    Image(systemName: "gearshape")
                }
                .buttonStyle(.borderless)
                .help("Réglages")
            }
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField("Rechercher", text: $searchText)
                    .textFieldStyle(.plain)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(8)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
        }
        .padding(12)
    }

    private var footer: some View {
        HStack {
            Toggle(isOn: $favoritesOnly) {
                Label("Favoris", systemImage: favoritesOnly ? "star.fill" : "star")
            }
            .toggleStyle(.button)
            .controlSize(.small)

            Spacer()

            Button(action: copyAll) {
                Label("Tout copier", systemImage: "doc.on.doc")
            }
            .controlSize(.small)

            Button(role: .destructive, action: clearAll) {
                Image(systemName: "trash")
            }
            .controlSize(.small)
            .help("Vider l'historique (favoris conservés)")
        }
        .padding(12)
    }

    @ViewBuilder private var toast: some View {
        if let toastMessage {
            Text(toastMessage)
                .font(.callout)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial, in: Capsule())
                .overlay(Capsule().stroke(.quaternary))
                .padding(.bottom, 64)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }

    private func showToast(_ message: String) {
        withAnimation { toastMessage = message }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation { toastMessage = nil }
        }
    }

    private func currentItems() -> [ClipItem] {
        let descriptor = FetchDescriptor<ClipItem>(
            predicate: ClipItem.predicate(searchText: searchText, favoritesOnly: favoritesOnly),
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    private func copyAll() {
        let count = ClipboardWriter.copyAll(currentItems())
        showToast(count > 0 ? "Tout copié (\(count) éléments)" : "Aucun texte à copier")
    }

    private func clearAll() {
        for item in currentItems() where !item.isFavorite {
            modelContext.delete(item)
        }
        try? modelContext.save()
        showToast("Historique vidé")
    }
}
