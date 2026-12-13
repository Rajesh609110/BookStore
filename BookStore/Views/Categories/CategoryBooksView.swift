import SwiftUI

struct CategoryBooksView: View {
    let viewModel: CategoryBooksViewModel
    @Environment(Router.self) private var router

    var body: some View {
        content
            .navigationTitle(viewModel.category)
            .navigationBarTitleDisplayMode(.large)
            .task { if case .idle = viewModel.state { await viewModel.load() } }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ErrorStateView(message: message) { Task { await viewModel.load() } }
        case .loaded(let books) where books.isEmpty:
            EmptyStateView(title: "No Books", systemImage: "book.closed",
                           message: "There are no books in this category yet.")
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
