import SwiftUI

@main
struct UsagressApp: App {
    @State private var store = UsageStore()

    var body: some Scene {
        MenuBarExtra {
            MenuPanelView(store: store)
        } label: {
            MenuBarProgressLabel(presentation: store.menuBarPresentation)
        }
        .menuBarExtraStyle(.window)
    }
}
