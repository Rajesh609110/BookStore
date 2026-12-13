import Foundation

struct Category: Identifiable, Hashable, Sendable {
    let name: String
    let bookCount: Int

    var id: String { name }
}
