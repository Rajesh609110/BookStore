import Foundation

/// Backs the Profile tab: order history from persistence.
@MainActor
@Observable
final class ProfileViewModel {
    private(set) var orders: [Order] = []
    private let persistence: any PersistenceService

    init(persistence: any PersistenceService) {
        self.persistence = persistence
        self.orders = persistence.loadOrders()
    }

    var totalSpent: Decimal { orders.reduce(0) { $0 + $1.summary.total } }

    func reload() {
        orders = persistence.loadOrders()
    }
}
