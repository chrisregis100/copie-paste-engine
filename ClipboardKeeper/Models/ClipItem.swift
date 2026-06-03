import Foundation
import SwiftData

enum ClipKind: String, Codable, CaseIterable {
    case text
    case image
    case file
}

@Model
final class ClipItem {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var kindRaw: String
    var textContent: String?
    @Attribute(.externalStorage) var imageData: Data?
    var fileURLStrings: [String]?
    var preview: String
    var isFavorite: Bool

    var kind: ClipKind {
        get { ClipKind(rawValue: kindRaw) ?? .text }
        set { kindRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        kind: ClipKind,
        textContent: String? = nil,
        imageData: Data? = nil,
        fileURLStrings: [String]? = nil,
        preview: String,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.createdAt = createdAt
        self.kindRaw = kind.rawValue
        self.textContent = textContent
        self.imageData = imageData
        self.fileURLStrings = fileURLStrings
        self.preview = preview
        self.isFavorite = isFavorite
    }
}

extension ClipItem {
    /// Shared filter used by both the live `@Query` list and manual fetches
    /// (e.g. "copy all" / "clear"). Keeps display and bulk actions in sync.
    static func predicate(searchText: String, favoritesOnly: Bool) -> Predicate<ClipItem> {
        #Predicate<ClipItem> { item in
            (!favoritesOnly || item.isFavorite)
                && (searchText.isEmpty || item.preview.localizedStandardContains(searchText))
        }
    }
}
