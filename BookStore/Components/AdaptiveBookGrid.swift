import SwiftUI

/// Adaptive grid: column count follows available width, so the same view
/// serves iPhone (2 cols), iPad portrait (3-4) and iPad landscape (5+).
/// Horizontal padding is the caller's responsibility.
struct AdaptiveBookGrid: View {
    let books: [Book]
    let onSelect: (Book) -> Void

    @Environment(\.horizontalSizeClass) private var sizeClass

    private var minimumItemWidth: CGFloat { sizeClass == .regular ? 190 : 150 }

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: minimumItemWidth), spacing: Spacing.m, alignment: .top)],
            spacing: Spacing.l
        ) {
            ForEach(books) { book in
                Button { onSelect(book) } label: { BookCard(book: book) }
                    .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    ScrollView { AdaptiveBookGrid(books: MockData.books) { _ in }.screenPadding() }
}
