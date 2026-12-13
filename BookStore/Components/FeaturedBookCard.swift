import SwiftUI

/// Wide card for horizontal "Featured" carousels.
struct FeaturedBookCard: View {
    let book: Book

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.m) {
            BookCoverView(book: book)
                .frame(width: 96)
            VStack(alignment: .leading, spacing: Spacing.s) {
                Text(book.category.uppercased())
                    .typography(.overline)
                    .foregroundStyle(AppColor.accent)
                Text(book.title)
                    .typography(.headline)
                    .lineLimit(3)
                Text(book.author)
                    .typography(.caption)
                    .foregroundStyle(AppColor.secondaryText)
                    .lineLimit(1)
                Spacer(minLength: Spacing.xs)
                RatingView(rating: book.rating)
                Text(book.price.currencyString).typography(.price)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 320, alignment: .leading)
        .cardStyle()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    FeaturedBookCard(book: MockData.books[2]).padding()
}
