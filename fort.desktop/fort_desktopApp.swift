//
//  fort_desktopApp.swift
//  fort.desktop
//
//  Created by ryni on 12/12/26.
//

import SwiftUI

@main
struct fort_desktopApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .commands {
            CommandMenu("Social") {}
        }
    }
}
