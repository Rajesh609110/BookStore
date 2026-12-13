import SwiftUI

struct BookDetailView: View {
    let viewModel: BookDetailViewModel
    @Environment(CartViewModel.self) private var cart
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .task { if case .idle = viewModel.state { await viewModel.load() } }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        case .failed(let message):
            ErrorStateView(message: message) { Task { await viewModel.load() } }
        case .loaded(let book):
            ScrollView {
                // Side-by-side on regular width (iPad), stacked on compact (iPhone).
                let layout = sizeClass == .regular
                    ? AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.xl))
                    : AnyLayout(VStackLayout(alignment: .center, spacing: Spacing.l))
                layout {
                    BookCoverView(book: book)
                        .frame(maxWidth: sizeClass == .regular ? 300 : 220)
                        .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
                    info(for: book)
                }
                .padding(Spacing.m)
                .readableContentWidth()
            }
        }
    }

    private func info(for book: Book) -> some View {
        let inCart = cart.quantity(of: book.id)

        return VStack(alignment: .leading, spacing: Spacing.m) {
            Text(book.category.uppercased())
                .typography(.overline)
                .foregroundStyle(AppColor.accent)
            Text(book.title).typography(.largeTitle)
            Text("by \(book.author)")
                .typography(.headline)
                .foregroundStyle(AppColor.secondaryText)
            HStack(spacing: Spacing.m) {
                RatingView(rating: book.rating)
                stockLabel(for: book)
            }
            Text(book.price.currencyString).typography(.price)
            Divider()
            Text("About this book").typography(.headline)
            Text(book.synopsis).typography(.body)

            VStack(spacing: Spacing.s) {
                PrimaryButton(
                    title: book.isInStock ? "Add to Cart" : "Out of Stock",
                    systemImage: book.isInStock ? "cart.badge.plus" : nil,
                    isEnabled: book.isInStock && inCart < book.stock
                ) {
                    cart.add(book)
                }
                if inCart > 0 {
                    Label("\(inCart) in your cart", systemImage: "checkmark.circle.fill")
                        .typography(.caption)
                        .foregroundStyle(AppColor.success)
                }
            }
            .padding(.top, Spacing.s)
        }
        .frame(maxWidth: 520, alignment: .leading)
        .sensoryFeedback(.success, trigger: inCart)
    }

    @ViewBuilder
    private func stockLabel(for book: Book) -> some View {
        if !book.isInStock {
            Label("Out of stock", systemImage: "xmark.circle").foregroundStyle(AppColor.error)
        } else if book.stock <= 5 {
            Label("Only \(book.stock) left", systemImage: "exclamationmark.circle").foregroundStyle(.orange)
        } else {
            Label("In stock", systemImage: "checkmark.circle").foregroundStyle(AppColor.success)
        }
    }
}
