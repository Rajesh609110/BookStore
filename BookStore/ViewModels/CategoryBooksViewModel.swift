import Foundation

@MainActor
@Observable
final class CategoryBooksViewModel {
    let category: String
    private(set) var state: LoadState<[Book]> = .idle
    private let service: any BookService

    init(category: String, service: any BookService) {
        self.category = category
        self.service = service
    }

    func load() async {
        state = .loading
        do {
            state = .loaded(try await service.books(inCategory: category))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
