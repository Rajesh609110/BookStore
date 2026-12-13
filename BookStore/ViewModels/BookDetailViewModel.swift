import Foundation

@MainActor
@Observable
final class BookDetailViewModel {
    let bookID: Book.ID
    private(set) var state: LoadState<Book> = .idle
    private let service: any BookService

    init(bookID: Book.ID, service: any BookService) {
        self.bookID = bookID
        self.service = service
    }

    func load() async {
        state = .loading
        do {
            state = .loaded(try await service.book(id: bookID))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
