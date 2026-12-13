import SwiftUI

/// Grid cell used in all book grids.
struct BookCard: View {
    let book: Book

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            BookCoverView(book: book)
            Text(book.title)
                .typography(.headline)
                .lineLimit(2, reservesSpace: true)
            Text(book.author)
                .typography(.caption)
                .foregroundStyle(AppColor.secondaryText)
                .lineLimit(1)
            HStack {
                Text(book.price.currencyString).typography(.subheadline).fontWeight(.medium)
                Spacer(minLength: Spacing.xs)
                RatingView(rating: book.rating)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    BookCard(book: MockData.books[0]).frame(width: 160).padding()
}
