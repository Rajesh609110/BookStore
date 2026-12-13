import SwiftUI

struct SearchView: View {
    @Bindable var viewModel: SearchViewModel
    @Environment(Router.self) private var router

    var body: some View {
        content
            .navigationTitle("Search")
            .searchable(text: $viewModel.query, prompt: "Title or author")
            .onChange(of: viewModel.query) { viewModel.queryChanged() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            EmptyStateView(title: "Search Books", systemImage: "magnifyingglass",
                           message: "Find books by title or author.")
        case .loading:
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ErrorStateView(message: message) { viewModel.queryChanged() }
        case .loaded(let books) where books.isEmpty:
            EmptyStateView(title: "No Results", systemImage: "book.closed",
                           message: "Try a different title or author.")
        case .loaded(let books):
            ScrollView {
                AdaptiveBookGrid(books: books) { router.push(.bookDetail($0.id)) }
                    .screenPadding()
                    .padding(.vertical, Spacing.m)
                    .readableContentWidth()
            }
        }
    }
}
