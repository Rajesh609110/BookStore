import SwiftUI

struct CartView: View {
    @Environment(CartViewModel.self) private var cart
    @Environment(Router.self) private var router
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        Group {
            if cart.items.isEmpty {
                EmptyStateView(title: "Your Cart is Empty", systemImage: "cart",
                               message: "Books you add will appear here.")
            } else if sizeClass == .regular {
                regularLayout
            } else {
                compactLayout
            }
        }
        .navigationTitle("Cart")
    }

    // MARK: iPhone: list with a pinned checkout bar

    private var compactLayout: some View {
        itemList
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: Spacing.m) {
                    OrderSummaryCard(summary: cart.summary)
                    checkoutButton
                }
                .padding(Spacing.m)
                .background(.bar)
            }
    }

    // MARK: iPad: list on the left, summary panel on the right

    private var regularLayout: some View {
        HStack(alignment: .top, spacing: Spacing.l) {
            itemList
            VStack(spacing: Spacing.m) {
                SectionHeader(title: "Order Summary")
                OrderSummaryCard(summary: cart.summary)
                checkoutButton
            }
            .cardStyle()
            .frame(width: Layout.sidePanelWidth)
        }
        .padding(Spacing.m)
        .readableContentWidth()
    }

    private var itemList: some View {
        List {
            ForEach(cart.items) { item in
                CartRow(item: item) { quantity in
                    cart.setQuantity(quantity, forBookID: item.id)
                }
            }
            .onDelete { cart.remove(atOffsets: $0) }
        }
        .listStyle(.plain)
    }

    private var checkoutButton: some View {
        PrimaryButton(title: "Checkout", systemImage: "creditcard") {
            router.push(.checkout)
        }
    }
}

struct CartRow: View {
    let item: CartItem
    let onQuantityChange: (Int) -> Void

    var body: some View {
        HStack(spacing: Spacing.m) {
            BookCoverView(book: item.book)
                .frame(width: 56)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(item.book.title).typography(.headline).lineLimit(2)
                Text(item.book.author)
                    .typography(.caption)
                    .foregroundStyle(AppColor.secondaryText)
                Text(item.book.price.currencyString).typography(.subheadline)
            }
            Spacer(minLength: Spacing.s)
            VStack(alignment: .trailing, spacing: Spacing.s) {
                QuantityStepper(
                    quantity: item.quantity,
                    range: 1...max(item.book.stock, 1),
                    onChange: onQuantityChange
                )
                Text(item.subtotal.currencyString)
                    .typography(.subheadline)
                    .fontWeight(.semibold)
                    .monospacedDigit()
            }
        }
        .padding(.vertical, Spacing.xs)
    }
}

#Preview {
    let container = DependencyContainer.preview()
    AppNavigationStack { CartView() }
        .environment(container)
        .environment(container.cartViewModel)
        .task { container.cartViewModel.add(MockData.books[0]) }
}
