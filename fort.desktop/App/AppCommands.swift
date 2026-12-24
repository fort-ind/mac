import SwiftUI

struct AppCommands: Commands {
    let windows: WindowRegistry
    let preferences: Preferences

    var body: some Commands {
        AppMenuCommands()
        FileCommands(windows: windows)
        EditCommands(windows: windows)
        ViewCommands(windows: windows, preferences: preferences)
        GoCommands(windows: windows)
        NoteCommands()
        PlaybackCommands()
        WindowCommands()
        HelpCommands(windows: windows)
    }
}

private struct AppMenuCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button("menu.app.about", action: AboutPanel.show)
            Button("menu.app.updates") {}
                .disabled(true)
        }
    }
}

private struct FileCommands: Commands {
    let windows: WindowRegistry

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("menu.file.newNote") {}
                .keyboardShortcut("n")
                .disabled(true)
            Button("menu.file.newWindow", action: windows.openMainWindow)
                .keyboardShortcut("n", modifiers: [.command, .option])
            DetachCommand(windows: windows)
        }
        CommandGroup(before: .importExport) {
            Button("menu.file.share") {}
                .disabled(true)
        }
    }
}

private struct EditCommands: Commands {
    let windows: WindowRegistry

    var body: some Commands {
        CommandGroup(after: .pasteboard) {
            Button("menu.edit.copyLink") {}
                .keyboardShortcut("c", modifiers: [.command, .shift])
                .disabled(true)
            Divider()
            Menu("menu.edit.find") {
                SearchCommand(windows: windows)
            }
        }
    }
}

private struct ViewCommands: Commands {
    let windows: WindowRegistry
    let preferences: Preferences

    var body: some Commands {
        CommandGroup(replacing: .sidebar) {
            SidebarCommand(windows: windows)
            Divider()
            ForEach(Self.places, id: \.item) { place in
                Button(LocalizedStringKey(place.item.titleKey)) { windows.show(place.item) }
                    .keyboardShortcut(place.key)
            }
            Divider()
            Button("menu.view.filter") {}
                .disabled(true)
            Button("menu.view.refresh") {}
                .keyboardShortcut("r")
                .disabled(true)
            Divider()
            TextSizeCommands(preferences: preferences)
            Divider()
        }
    }

    static let places: [(item: SidebarItem, key: KeyEquivalent)] = [
        (.timeline(.home), "1"),
        (.timeline(.following), "2"),
        (.timeline(.local), "3"),
        (.timeline(.social), "4"),
        (.timeline(.global), "5"),
        (.notifications, "6"),
        (.profile, "7")
    ]
}

private struct DetachCommand: View {
    @ObservedObject var windows: WindowRegistry

    var body: some View {
        Button("menu.file.openInNewWindow", action: windows.openDetachable)
            .keyboardShortcut("o", modifiers: [.command, .option])
            .disabled(windows.menu.detachable == nil)
    }
}

private struct SearchCommand: View {
    @ObservedObject var windows: WindowRegistry

    var body: some View {
        Button("menu.edit.search", action: windows.focusSearch)
            .keyboardShortcut("f")
            .disabled(!windows.menu.canSearch)
    }
}

private struct SidebarCommand: View {
    @ObservedObject var windows: WindowRegistry

    var body: some View {
        Button(windows.menu.isSidebarHidden ? "menu.view.showSidebar" : "menu.view.hideSidebar") {
            windows.toggleSidebar()
        }
        .keyboardShortcut("s", modifiers: [.command, .control])
        .disabled(!windows.menu.canToggleSidebar)
    }
}

private struct HistoryCommands: View {
    @ObservedObject var windows: WindowRegistry

    var body: some View {
        Button("go.back", action: windows.back)
            .keyboardShortcut("[")
            .disabled(!windows.menu.canGoBack)
        Button("go.forward", action: windows.forward)
            .keyboardShortcut("]")
            .disabled(!windows.menu.canGoForward)
    }
}

private struct TextSizeCommands: View {
    @ObservedObject var preferences: Preferences

    var body: some View {
        let size = preferences.textSize
        Button("menu.view.textBigger") { preferences.textSize = size.bigger }
            .keyboardShortcut("+")
            .disabled(size.bigger == size)
        Button("menu.view.textSmaller") { preferences.textSize = size.smaller }
            .keyboardShortcut("-")
            .disabled(size.smaller == size)
        Button("menu.view.textActual") { preferences.textSize = .actual }
            .keyboardShortcut("0")
            .disabled(size == .actual)
    }
}

private struct GoCommands: Commands {
    let windows: WindowRegistry

    var body: some Commands {
        CommandMenu("menu.go") {
            HistoryCommands(windows: windows)
            Divider()
            Button("sidebar.home") { windows.show(.home) }
                .keyboardShortcut("h", modifiers: [.command, .shift])
            Button("sidebar.games") { windows.show(.games) }
                .keyboardShortcut("g", modifiers: [.command, .shift])
            Divider()
            Button("menu.go.open") {}
                .keyboardShortcut("o", modifiers: [.command, .shift])
                .disabled(true)
        }
    }
}

private struct NoteCommands: Commands {
    var body: some Commands {
        CommandMenu("menu.note") {
            Group {
                Button("menu.note.reply") {}
                Button("menu.note.like") {}
                Button("menu.note.react") {}
                Button("menu.note.renote") {}
                Button("menu.note.quote") {}
                Button("menu.note.favorite") {}
            }
            .disabled(true)
            Divider()
            Group {
                Button("menu.note.translate") {}
                Button("menu.note.mute") {}
            }
            .disabled(true)
            Divider()
            Group {
                Button("menu.note.edit") {}
                Button("menu.note.pin") {}
                Button("menu.note.delete") {}
            }
            .disabled(true)
        }
    }
}

private struct PlaybackCommands: Commands {
    var body: some Commands {
        CommandMenu("menu.playback") {
            Group {
                Button("menu.playback.play") {}
                Divider()
                Button("menu.playback.skipForward") {}
                Button("menu.playback.skipBack") {}
                Divider()
                Button("menu.playback.louder") {}
                Button("menu.playback.quieter") {}
            }
            .disabled(true)
        }
    }
}

private struct WindowCommands: Commands {
    var body: some Commands {
        CommandGroup(after: .windowArrangement) {
            Button("menu.window.miniPlayer") {}
                .disabled(true)
        }
    }
}

private struct HelpCommands: Commands {
    let windows: WindowRegistry

    var body: some Commands {
        CommandGroup(replacing: .help) {
            Button("menu.help.help") { Links.open(Links.help) }
            Button("menu.help.whatsNew") { Links.open(Links.releases) }
            Button("menu.help.welcome", action: windows.showWelcome)
            Divider()
            Button("menu.help.reportBug") { Links.open(Links.issues) }
        }
    }
}
