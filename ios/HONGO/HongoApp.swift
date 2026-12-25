import SwiftUI

@main
struct HongoApp: App {
    @StateObject private var model = BrowserModel()
    @AppStorage("theme") private var theme = "black"

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(model)
                .preferredColorScheme(theme == "light" ? .light : .dark)
        }
    }
}
