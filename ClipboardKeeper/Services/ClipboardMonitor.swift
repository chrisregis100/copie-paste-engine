import AppKit
import Foundation
import SwiftData

/// Polls `NSPasteboard.general.changeCount` every 0.5s (macOS exposes no push
/// event for pasteboard changes) and persists each new copy as a `ClipItem`.
@MainActor
final class ClipboardMonitor {
    static weak var shared: ClipboardMonitor?

    private let context: ModelContext
    private var lastChangeCount: Int
    private var timer: Timer?

    init(context: ModelContext) {
        self.context = context
        self.lastChangeCount = NSPasteboard.general.changeCount
        ClipboardMonitor.shared = self
    }

    func start() {
        guard timer == nil else { return }
        let timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.poll() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    /// Called right after we write to the pasteboard ourselves, so the next poll
    /// does not re-capture our own write as a brand new clip.
    func suppressNextCapture() {
        lastChangeCount = NSPasteboard.general.changeCount
    }

    private func poll() {
        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount
        ingest(pasteboard)
    }

    private func ingest(_ pasteboard: NSPasteboard) {
        if let urls = pasteboard.readObjects(
            forClasses: [NSURL.self],
            options: [.urlReadingFileURLsOnly: true]
        ) as? [URL], !urls.isEmpty {
            let preview = urls.count == 1 ? urls[0].lastPathComponent : "\(urls.count) fichiers"
            insert(ClipItem(
                kind: .file,
                fileURLStrings: urls.map { $0.absoluteString },
                preview: preview
            ))
            return
        }

        if let data = pasteboard.data(forType: .png) ?? pasteboard.data(forType: .tiff),
           let image = NSImage(data: data) {
            let preview = "Image \(Int(image.size.width))×\(Int(image.size.height))"
            insert(ClipItem(kind: .image, imageData: data, preview: preview))
            return
        }

        if let string = pasteboard.string(forType: .string),
           !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            insert(ClipItem(kind: .text, textContent: string, preview: String(string.prefix(200))))
            return
        }
    }

    private func insert(_ item: ClipItem) {
        if let recent = mostRecent(), isDuplicate(recent, item) { return }
        context.insert(item)
        try? context.save()
        enforceLimit()
    }

    private func mostRecent() -> ClipItem? {
        var descriptor = FetchDescriptor<ClipItem>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    private func isDuplicate(_ existing: ClipItem, _ candidate: ClipItem) -> Bool {
        guard existing.kindRaw == candidate.kindRaw else { return false }
        switch candidate.kind {
        case .text: return existing.textContent == candidate.textContent
        case .image: return existing.imageData == candidate.imageData
        case .file: return existing.fileURLStrings == candidate.fileURLStrings
        }
    }

    private func enforceLimit() {
        let limit = UserDefaults.standard.integer(forKey: "historyLimit")
        guard limit > 0 else { return }
        let descriptor = FetchDescriptor<ClipItem>(
            predicate: #Predicate { !$0.isFavorite },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        guard let items = try? context.fetch(descriptor), items.count > limit else { return }
        for item in items[limit...] { context.delete(item) }
        try? context.save()
    }
}
