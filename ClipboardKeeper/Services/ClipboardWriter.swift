import AppKit

/// Writes clips back to the system pasteboard, for single-item copy and the
/// "copy all" concatenation.
enum ClipboardWriter {
    @MainActor
    static func copy(_ item: ClipItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        switch item.kind {
        case .text:
            if let text = item.textContent { pasteboard.setString(text, forType: .string) }
        case .image:
            if let data = item.imageData, let image = NSImage(data: data) {
                pasteboard.writeObjects([image])
            }
        case .file:
            if let strings = item.fileURLStrings {
                let urls = strings.compactMap { URL(string: $0) }.map { $0 as NSURL }
                if !urls.isEmpty { pasteboard.writeObjects(urls) }
            }
        }
        ClipboardMonitor.shared?.suppressNextCapture()
    }

    /// Concatenates the text content of the provided items (in display order)
    /// with blank-line separators and writes the result to the pasteboard.
    /// Returns the number of text items that were combined.
    @MainActor
    @discardableResult
    static func copyAll(_ items: [ClipItem]) -> Int {
        let texts = items.compactMap { $0.textContent }.filter { !$0.isEmpty }
        guard !texts.isEmpty else { return 0 }
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(texts.joined(separator: "\n\n"), forType: .string)
        ClipboardMonitor.shared?.suppressNextCapture()
        return texts.count
    }
}
