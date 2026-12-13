import Foundation

/// Read-only catalog access. The mock implementation can be replaced by a
/// network-backed one built on `APIClient` without touching any view model.
protocol BookService: Sendable {
    func featuredBooks() async throws -> [Book]
    func categories() async throws -> [Category]
    /// `nil` returns the whole catalog.
    func books(inCategory category: String?) async throws -> [Book]
    func searchBooks(matching query: String) async throws -> [Book]
    func book(id: Book.ID) async throws -> Book
}

enum BookServiceError: Error, LocalizedError {
    case notFound

    var errorDescription: String? {
        switch self {
        case .notFound: "This book could not be found."
        }
    }
}

struct MockBookService: BookService {
    var books: [Book] = MockData.books
    var latency: Duration = .milliseconds(300)

    func featuredBooks() async throws -> [Book] {
        try await Task.sleep(for: latency)
        return books.filter { $0.rating >= 4.7 }.sorted { $0.rating > $1.rating }
    }

    func categories() async throws -> [Category] {
        try await Task.sleep(for: latency)
        return Dictionary(grouping: books, by: \.category)
            .map { Category(name: $0.key, bookCount: $0.value.count) }
            .sorted { $0.name < $1.name }
    }

    func books(inCategory category: String?) async throws -> [Book] {
        try await Task.sleep(for: latency)
        guard let category else { return books }
        return books.filter { $0.category == category }
    }

    func searchBooks(matching query: String) async throws -> [Book] {
        try await Task.sleep(for: latency)
        return books.filter {
            $0.title.localizedCaseInsensitiveContains(query)
                || $0.author.localizedCaseInsensitiveContains(query)
        }
    }

    func book(id: Book.ID) async throws -> Book {
        try await Task.sleep(for: latency)
        guard let book = books.first(where: { $0.id == id }) else {
            throw BookServiceError.notFound
        }
        return book
    }
}
