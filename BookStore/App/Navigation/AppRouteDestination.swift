import SwiftUI

/// Maps a route to its screen and builds the screen's view model via the container.
struct AppRouteDestination: View {
    let route: AppRoute
    @Environment(DependencyContainer.self) private var container

    var body: some View {
        switch route {
        case .bookDetail(let id):
            ViewModelHost(make: container.makeBookDetailViewModel(bookID: id)) {
                BookDetailView(viewModel: $0)
            }
        case .category(let name):
            ViewModelHost(make: container.makeCategoryBooksViewModel(category: name)) {
                CategoryBooksView(viewModel: $0)
            }
        case .checkout:
            ViewModelHost(make: container.makeCheckoutViewModel()) {
                CheckoutView(viewModel: $0)
            }
        case .orderConfirmation(let order):
            OrderConfirmationView(order: order)
        }
    }
}
