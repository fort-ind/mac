//
//  ContentView.swift
//  fort.desktop
//
//  Created by ryni on 12/12/26.
//

import SwiftUI

enum Page: String, CaseIterable, Identifiable {
    case one = "Page 1"
    case two = "Page 2"
    case three = "Page 3"
    case four = "Page 4"
    case five = "Page 5"

    var id: Self { self }
}

struct ContentView: View {
    @State private var selection: Page? = .one

    var body: some View {
        if #available(macOS 13.0, *) {
            NavigationSplitView {
                sidebar
            } detail: {
                detail
            }
        } else {
            NavigationView {
                sidebar
                detail
            }
        }
    }

    private var sidebar: some View {
        List(Page.allCases, selection: $selection) { page in
            Text(page.rawValue)
        }
        .listStyle(.sidebar)
    }

    @ViewBuilder
    private var detail: some View {
        switch selection {
        case .one: PageOne()
        case .two: PageTwo()
        case .three: PageThree()
        case .four: PageFour()
        case .five: PageFive()
        case nil: Color.clear
        }
    }
}

struct PageOne: View {
    var body: some View {
        Color.clear.navigationTitle("Page 1")
    }
}

struct PageTwo: View {
    var body: some View {
        Color.clear.navigationTitle("Page 2")
    }
}

struct PageThree: View {
    var body: some View {
        Color.clear.navigationTitle("Page 3")
    }
}

struct PageFour: View {
    var body: some View {
        Color.clear.navigationTitle("Page 4")
    }
}

struct PageFive: View {
    var body: some View {
        Color.clear.navigationTitle("Page 5")
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
