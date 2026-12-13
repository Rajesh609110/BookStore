import Foundation

/// Local storage for the cart and order history.
/// Main-actor isolated: every caller is a view model, so no locking is needed.
@MainActor
protocol PersistenceService {
    func loadCart() -> [CartItem]
    func saveCart(_ items: [CartItem])
    /// Newest first.
    func loadOrders() -> [Order]
    func saveOrders(_ orders: [Order])
}

extension PersistenceService {
    func addOrder(_ order: Order) {
        saveOrders([order] + loadOrders())
    }
}

/// JSON-in-`UserDefaults` storage. Adequate for a cart and a short order history;
/// move to SwiftData if the data grows or needs querying.
@MainActor
final class UserDefaultsPersistenceService: PersistenceService {
    private enum Key {
        static let cart = "bookstore.cart.v1"
        static let orders = "bookstore.orders.v1"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func loadCart() -> [CartItem] { decode(forKey: Key.cart) ?? [] }
    func saveCart(_ items: [CartItem]) { encode(items, forKey: Key.cart) }
    func loadOrders() -> [Order] { decode(forKey: Key.orders) ?? [] }
    func saveOrders(_ orders: [Order]) { encode(orders, forKey: Key.orders) }

    private func decode<T: Decodable>(forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        // A corrupt or outdated payload must never crash the app; start fresh instead.
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func encode<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}

/// Non-persistent storage for previews and tests.
@MainActor
final class InMemoryPersistenceService: PersistenceService {
    private var cart: [CartItem]
    private var orders: [Order]

    init(cart: [CartItem] = [], orders: [Order] = []) {
        self.cart = cart
        self.orders = orders
    }

    func loadCart() -> [CartItem] { cart }
    func saveCart(_ items: [CartItem]) { cart = items }
    func loadOrders() -> [Order] { orders }
    func saveOrders(_ orders: [Order]) { self.orders = orders }
}
