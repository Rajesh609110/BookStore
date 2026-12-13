import SwiftUI

struct OrderConfirmationView: View {
    let order: Order
    @Environment(Router.self) private var router

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.l) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(AppColor.success)
                    .accessibilityHidden(true)
                VStack(spacing: Spacing.xs) {
                    Text("Thank you!").typography(.largeTitle)
                    Text("Order \(order.id) has been placed.")
                        .typography(.subheadline)
                        .foregroundStyle(AppColor.secondaryText)
                }

                VStack(alignment: .leading, spacing: Spacing.m) {
                    Text("Shipping to").typography(.headline)
                    Text("\(order.address.fullName)\n\(order.address.street)\n\(order.address.city) \(order.address.postalCode)")
                        .typography(.body)
                    Label(order.paymentMethod.title, systemImage: order.paymentMethod.symbolName)
                        .typography(.subheadline)
                    Divider()
                    OrderSummaryCard(summary: order.summary)
                }
                .cardStyle()
                .frame(maxWidth: 520)

                PrimaryButton(title: "Continue Shopping", systemImage: "books.vertical") {
                    router.popToRoot()
                }
                .frame(maxWidth: 520)
            }
            .padding(Spacing.m)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle("Order Placed")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden()
        .sensoryFeedback(.success, trigger: order.id)
    }
}
