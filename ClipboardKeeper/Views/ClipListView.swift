import SwiftData
import SwiftUI

struct ClipListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [ClipItem]
    private let onCopied: (String) -> Void

    init(searchText: String, favoritesOnly: Bool, onCopied: @escaping (String) -> Void) {
        self.onCopied = onCopied
        _items = Query(
            filter: ClipItem.predicate(searchText: searchText, favoritesOnly: favoritesOnly),
            sort: \.createdAt,
            order: .reverse
        )
    }

    var body: some View {
        if items.isEmpty {
            ContentUnavailableView(
                "Aucune copie",
                systemImage: "tray",
                description: Text("Vos copies apparaîtront ici automatiquement.")
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(items) { item in
                        ClipRowView(
                            item: item,
                            onCopy: { copy(item) },
                            onToggleFavorite: { toggleFavorite(item) },
                            onDelete: { delete(item) }
                        )
                    }
                }
                .padding(8)
            }
        }
    }

    private func copy(_ item: ClipItem) {
        ClipboardWriter.copy(item)
        onCopied("Copié dans le presse-papier")
    }

    private func toggleFavorite(_ item: ClipItem) {
        item.isFavorite.toggle()
        try? modelContext.save()
    }

    private func delete(_ item: ClipItem) {
        modelContext.delete(item)
        try? modelContext.save()
    }
}
