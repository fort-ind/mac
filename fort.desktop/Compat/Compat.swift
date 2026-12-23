import AppKit

@MainActor
enum Compat {
    static func confirm(
        title: String,
        message: String,
        action: String,
        isDestructive: Bool = false,
        in window: NSWindow? = NSApp.keyWindow
    ) async -> Bool {
        let alert = confirmation(title: title, message: message, action: action, isDestructive: isDestructive)
        guard let window = window else {
            return alert.runModal() == .alertFirstButtonReturn
        }
        return await withCheckedContinuation { continuation in
            alert.beginSheetModal(for: window) { response in
                continuation.resume(returning: response == .alertFirstButtonReturn)
            }
        }
    }

    static func confirmation(title: String, message: String, action: String, isDestructive: Bool) -> NSAlert {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.addButton(withTitle: action).hasDestructiveAction = isDestructive
        alert.addButton(withTitle: Strings.text("common.cancel")).keyEquivalent = "\u{1b}"
        return alert
    }
}
