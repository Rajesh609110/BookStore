import SwiftUI

/// Order history. Reloads on appear so a just-placed order shows up when
/// the user switches to this tab.
struct ProfileView: View {
    let viewModel: ProfileViewModel

    var body: some View {
        Group {
            if viewModel.orders.isEmpty {
                EmptyStateView(title: "No Orders Yet", systemImage: "shippingbox",
                               message: "Orders you place will appear here.")
            } else {
                List {
                    Section {
                        LabeledContent("Orders", value: "\(viewModel.orders.count)")
                        LabeledContent("Total spent", value: viewModel.totalSpent.currencyString)
                    }
                    Section("Order History") {
                        ForEach(viewModel.orders) { order in
                            OrderRow(order: order)
                        }
                    }
                }
            }
        }
        .navigationTitle("Profile")
        .onAppear { viewModel.reload() }
    }
}

struct OrderRow: View {
    let order: Order

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                Text(order.id).typography(.headline)
                Spacer()
                Text(order.summary.total.currencyString).typography(.subheadline).monospacedDigit()
            }
            Text(order.placedAt, format: .dateTime.day().month().year())
                .typography(.caption)
                .foregroundStyle(AppColor.secondaryText)
            Text(order.items.map { "\($0.quantity)× \($0.book.title)" }.joined(separator: ", "))
                .typography(.caption)
                .foregroundStyle(AppColor.secondaryText)
                .lineLimit(2)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    let container = DependencyContainer.preview()
    AppNavigationStack {
        ViewModelHost(make: container.makeProfileViewModel()) { ProfileView(viewModel: $0) }
    }
    .environment(container)
    .environment(container.cartViewModel)
}
