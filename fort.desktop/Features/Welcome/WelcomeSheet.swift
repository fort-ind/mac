import SwiftUI

struct WelcomeSheet: View {
    let close: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 72, height: 72)
                .accessibilityHidden(true)
            Text("welcome.title")
                .font(.title)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("welcome.title")
            Text("welcome.text")
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button("welcome.dismiss", action: close)
                .keyboardShortcut(.defaultAction)
                .padding(.top, 8)
                .accessibilityIdentifier("welcome.dismiss")
        }
        .padding(20)
        .frame(width: 360)
        .onExitCommand(perform: close)
    }
}
