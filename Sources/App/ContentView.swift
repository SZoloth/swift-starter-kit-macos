import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Image(systemName: "macwindow")
                .font(.system(size: 48))
                .foregroundStyle(Theme.Colors.accent)

            Text("StarterApp")
                .font(Theme.Typography.largeTitle)

            Text("Built with swift-starter-kit-macos")
                .font(Theme.Typography.body)
                .foregroundStyle(Theme.Colors.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background)
    }
}

#Preview {
    ContentView()
}
