import SwiftData

/// Single shared SwiftData container reused by the menu bar UI and the
/// background `ClipboardMonitor` so both operate on the same store.
enum PersistenceController {
    static let container: ModelContainer = {
        let schema = Schema([ClipItem.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
}
