import SwiftUI

@main
struct MyMacApp: App {
    var body: some Scene {
        WindowGroup {
            AppView()
        }
        .windowStyle(.hiddenTitleBar)
        .windowToolbarStyle(.unifiedCompact)
    }
}
