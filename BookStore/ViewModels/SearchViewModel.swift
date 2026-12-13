import Foundation

@MainActor
@Observable
final class SearchViewModel {
    var query = ""
    private(set) var state: LoadState<[Book]> = .idle
    private let service: any BookService
    private let debounce: Duration
    private var searchTask: Task<Void, Never>?

    init(service: any BookService, debounce: Duration = .milliseconds(300)) {
        self.service = service
        self.debounce = debounce
    }

    /// Debounced; cancels any in-flight search when the query changes.
    func queryChanged() {
        searchTask?.cancel()
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            state = .idle
            return
        }
        searchTask = Task { [weak self, debounce] in
            try? await Task.sleep(for: debounce)
            guard !Task.isCancelled, let self else { return }
            await self.performSearch(text)
        }
    }

    /// Resolves once the most recent debounced search has finished. For tests.
    func waitForSearch() async {
        await searchTask?.value
    }

    private func performSearch(_ text: String) async {
        state = .loading
        do {
            let results = try await service.searchBooks(matching: text)
            guard !Task.isCancelled else { return }
            state = .loaded(results)
        } catch is CancellationError {
            return
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
