import Foundation

/// Owns the cart rules (stock clamping, in-stock check) and persists every change.
@MainActor
@Observable
final class CartViewModel {
    private(set) var items: [CartItem]
    private let persistence: any PersistenceService

    init(persistence: any PersistenceService) {
        self.persistence = persistence
        self.items = persistence.loadCart()
    }

    var totalQuantity: Int { items.reduce(0) { $0 + $1.quantity } }
    var summary: OrderSummary { OrderSummary(items: items) }
    var total: Decimal { summary.total }

    func quantity(of bookID: Book.ID) -> Int {
        items.first { $0.id == bookID }?.quantity ?? 0
    }

    func add(_ book: Book, quantity: Int = 1) {
        guard book.isInStock, quantity > 0 else { return }
        if let index = items.firstIndex(where: { $0.id == book.id }) {
            setQuantity(items[index].quantity + quantity, forBookID: book.id)
        } else {
            items.append(CartItem(book: book, quantity: min(quantity, book.stock)))
            persist()
        }
    }

    /// A quantity of 0 or less removes the item. Values are clamped to stock.
    func setQuantity(_ quantity: Int, forBookID bookID: Book.ID) {
        guard let index = items.firstIndex(where: { $0.id == bookID }) else { return }
        guard quantity > 0 else {
            remove(bookID: bookID)
            return
        }
        items[index].quantity = min(quantity, max(items[index].book.stock, 1))
        persist()
    }

    func remove(bookID: Book.ID) {
        items.removeAll { $0.id == bookID }
        persist()
    }

    func remove(atOffsets offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        persist()
    }

    func clear() {
        items.removeAll()
        persist()
    }

    private func persist() {
        persistence.saveCart(items)
    }
}
