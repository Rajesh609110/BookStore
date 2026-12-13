import SwiftUI

/// Root tab container. Each tab owns an independent `NavigationStack` + `Router`.
/// On iPad (iOS 18+) `TabView` renders a top tab bar that can morph into a sidebar.
struct RootView: View {
    @Environment(DependencyContainer.self) private var container
    @Environment(CartViewModel.self) private var cart

    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                AppNavigationStack {
                    ViewModelHost(make: container.makeHomeViewModel()) { HomeView(viewModel: $0) }
                }
            }
            Tab("Search", systemImage: "magnifyingglass") {
                AppNavigationStack {
                    ViewModelHost(make: container.makeSearchViewModel()) { SearchView(viewModel: $0) }
                }
            }
            Tab("Cart", systemImage: "cart") {
                AppNavigationStack { CartView() }
            }
            .badge(cart.totalQuantity)
            Tab("Profile", systemImage: "person") {
                AppNavigationStack {
                    ViewModelHost(make: container.makeProfileViewModel()) { ProfileView(viewModel: $0) }
                }
            }
        }
    }
}

#Preview {
    let container = DependencyContainer.preview()
    RootView()
        .environment(container)
        .environment(container.cartViewModel)
}
