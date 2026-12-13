import SwiftUI

@main
struct BookStoreApp: App {
    @State private var container = DependencyContainer.live()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
                .environment(container.cartViewModel)
        }
    }
}
