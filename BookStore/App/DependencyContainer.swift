import Foundation

/// Composition root. Builds the object graph once and hands out factories for
/// view models, so views never construct their own dependencies.
@MainActor
@Observable
final class DependencyContainer {
    private let bookService: any BookService
    private let orderService: any OrderService
    private let persistence: any PersistenceService

    /// Shared across tabs (tab badge, book detail, cart screen, checkout).
    let cartViewModel: CartViewModel

    init(
        bookService: any BookService,
        orderService: any OrderService,
        persistence: any PersistenceService
    ) {
        self.bookService = bookService
        self.orderService = orderService
        self.persistence = persistence
        self.cartViewModel = CartViewModel(persistence: persistence)
    }

    // MARK: - Environments

    static func live() -> DependencyContainer {
        // Replace the mocks with network-backed services built on
        // `URLSessionAPIClient` when the backend is available.
        DependencyContainer(
            bookService: MockBookService(),
            orderService: MockOrderService(),
            persistence: UserDefaultsPersistenceService()
        )
    }

    static func preview() -> DependencyContainer {
        DependencyContainer(
            bookService: MockBookService(latency: .zero),
            orderService: MockOrderService(latency: .zero),
            persistence: InMemoryPersistenceService()
        )
    }

    // MARK: - View model factories

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(service: bookService)
    }

    func makeCategoryBooksViewModel(category: String) -> CategoryBooksViewModel {
        CategoryBooksViewModel(category: category, service: bookService)
    }

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(service: bookService)
    }

    func makeBookDetailViewModel(bookID: Book.ID) -> BookDetailViewModel {
        BookDetailViewModel(bookID: bookID, service: bookService)
    }

    func makeProfileViewModel() -> ProfileViewModel {
        ProfileViewModel(persistence: persistence)
    }

    /// Snapshots the current cart; the cart is cleared once the order succeeds.
    func makeCheckoutViewModel() -> CheckoutViewModel {
        let cart = cartViewModel
        return CheckoutViewModel(
            items: cart.items,
            orderService: orderService,
            persistence: persistence,
            clearCart: { cart.clear() }
        )
    }
}
