import Foundation

struct Book: Identifiable, Hashable, Sendable, Codable {
    let id: String
    let title: String
    let author: String
    let synopsis: String
    let category: String
    let price: Decimal
    let rating: Double
    let stock: Int
    let coverURL: URL?

    var isInStock: Bool { stock > 0 }
}
