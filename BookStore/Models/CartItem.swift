import Foundation

struct CartItem: Identifiable, Hashable, Sendable, Codable {
    let book: Book
    var quantity: Int

    var id: Book.ID { book.id }
    var subtotal: Decimal { book.price * Decimal(quantity) }
}
