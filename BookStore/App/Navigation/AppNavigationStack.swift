import SwiftUI

/// A `NavigationStack` with its own `Router` and the shared route mapping.
/// Every tab uses this, so routes resolve identically everywhere.
struct AppNavigationStack<Content: View>: View {
    @State private var router = Router()
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            content
                .navigationDestination(for: AppRoute.self) { AppRouteDestination(route: $0) }
        }
        .environment(router)
    }
}
