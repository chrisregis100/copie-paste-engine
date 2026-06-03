import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let toggleClipboard = Self(
        "toggleClipboard",
        default: .init(.v, modifiers: [.command, .shift])
    )
}
