import AppKit

@MainActor
enum AboutPanel {
    static func show() {
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
    }

    static var credits: NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        paragraph.paragraphSpacing = 6
        let base: [NSAttributedString.Key: Any] = [
            .font: NSFont.preferredFont(forTextStyle: .subheadline),
            .foregroundColor: NSColor.labelColor,
            .paragraphStyle: paragraph
        ]
        let text = NSMutableAttributedString(string: Strings.text("about.credits") + "\n", attributes: base)
        let links = [
            ("about.site", Links.site),
            ("about.source", Links.source),
            ("about.issues", Links.issues)
        ]
        for (index, link) in links.enumerated() {
            if index > 0 {
                text.append(NSAttributedString(string: " · ", attributes: base))
            }
            let attributes = base.merging([.link: link.1]) { $1 }
            text.append(NSAttributedString(string: Strings.text(link.0), attributes: attributes))
        }
        return text
    }
}
