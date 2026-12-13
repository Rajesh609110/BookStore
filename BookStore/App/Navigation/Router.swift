import SwiftUI

/// Owns the navigation path of a single tab. One instance per `NavigationStack`,
/// published to descendants through the environment.
@MainActor
@Observable
final class Router {
    var path = NavigationPath()

    func push(_ route: AppRoute) {
        path.append(route)
    }

    /// Discards the whole stack and shows `route` as the only pushed screen.
    func replaceStack(with route: AppRoute) {
        path = NavigationPath([route])
    }

    func popToRoot() {
        path = NavigationPath()
    }
}
