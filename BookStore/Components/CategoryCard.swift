import SwiftUI

/// Presentation-only mapping. Icons do not belong in the Domain layer.
extension Category {
    var symbolName: String {
        switch name {
        case "Technology": "laptopcomputer"
        case "Fiction": "sparkles"
        case "History": "building.columns"
        case "Self-Help": "figure.mind.and.body"
        case "Science": "atom"
        case "Mystery": "magnifyingglass"
        case "Biography": "person.text.rectangle"
        default: "book"
        }
    }
}

struct CategoryCard: View {
    let category: Category

    var body: some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: category.symbolName)
                .font(.title3)
                .foregroundStyle(AppColor.accent)
                .frame(width: 40, height: 40)
                .background(AppColor.accent.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(category.name).typography(.headline).lineLimit(1)
                Text("\(category.bookCount) books")
                    .typography(.caption)
                    .foregroundStyle(AppColor.secondaryText)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .cardStyle()
        .accessibilityElement(children: .combine)
    }
}

/// Adaptive grid of tappable category tiles.
struct CategoryGrid: View {
    let categories: [Category]
    let onSelect: (Category) -> Void

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 220), spacing: Spacing.m)],
            spacing: Spacing.m
        ) {
            ForEach(categories) { category in
                Button { onSelect(category) } label: { CategoryCard(category: category) }
                    .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    CategoryGrid(
        categories: [Category(name: "Fiction", bookCount: 2), Category(name: "Science", bookCount: 2)]
    ) { _ in }
    .padding()
}
