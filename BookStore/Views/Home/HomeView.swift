import SwiftUI

/// Pure presentation: renders state, forwards intent. No business logic.
struct HomeView: View {
    let viewModel: HomeViewModel
    @Environment(Router.self) private var router

    var body: some View {
        content
            .navigationTitle("Bookstore")
            .task { if case .idle = viewModel.state { await viewModel.load() } }
            .refreshable { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Loading books…").frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ErrorStateView(message: message) { Task { await viewModel.load() } }
        case .loaded(let content):
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {
                    featuredSection(content.featured)
                    categoriesSection(content.categories)
                    allBooksSection(content.allBooks)
                }
                .padding(.vertical, Spacing.m)
                .readableContentWidth()
            }
        }
    }

    private func featuredSection(_ books: [Book]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            SectionHeader(title: "Featured", subtitle: "Top rated by our readers")
                .screenPadding()
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: Spacing.m) {
                    ForEach(books) { book in
                        Button { router.push(.bookDetail(book.id)) } label: {
                            FeaturedBookCard(book: book)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .screenPadding()
            }
        }
    }

    private func categoriesSection(_ categories: [Category]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            SectionHeader(title: "Categories")
            CategoryGrid(categories: categories) { router.push(.category($0.name)) }
        }
        .screenPadding()
    }

    private func allBooksSection(_ books: [Book]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            SectionHeader(title: "All Books")
            AdaptiveBookGrid(books: books) { router.push(.bookDetail($0.id)) }
        }
        .screenPadding()
    }
}

#Preview {
    let container = DependencyContainer.preview()
    AppNavigationStack {
        ViewModelHost(make: container.makeHomeViewModel()) { HomeView(viewModel: $0) }
    }
    .environment(container)
    .environment(container.cartViewModel)
}
