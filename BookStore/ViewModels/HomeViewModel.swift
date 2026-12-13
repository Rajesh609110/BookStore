import Foundation

struct HomeContent {
    let featured: [Book]
    let categories: [Category]
    let allBooks: [Book]
}

@MainActor
@Observable
final class HomeViewModel {
    private(set) var state: LoadState<HomeContent> = .idle
    private let service: any BookService

    init(service: any BookService) {
        self.service = service
    }

    /// Loads all three sections concurrently.
    func load() async {
        // Keep existing content visible during pull-to-refresh.
        if state.value == nil { state = .loading }
        do {
            async let featured = service.featuredBooks()
            async let categories = service.categories()
            async let books = service.books(inCategory: nil)
            state = .loaded(HomeContent(
                featured: try await featured,
                categories: try await categories,
                allBooks: try await books
            ))
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
