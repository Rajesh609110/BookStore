import SwiftUI

struct PriceRow: View {
    let label: String
    let amount: Decimal
    var isTotal = false
    /// Shown instead of the amount when it is zero (e.g. "Free").
    var zeroText: String?

    var body: some View {
        HStack {
            Text(label)
                .typography(isTotal ? .headline : .subheadline)
                .foregroundStyle(isTotal ? .primary : AppColor.secondaryText)
            Spacer()
            Text(amount == 0 ? (zeroText ?? amount.currencyString) : amount.currencyString)
                .typography(isTotal ? .price : .subheadline)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Subtotal / shipping / tax / total breakdown. Used by cart, checkout and confirmation.
struct OrderSummaryCard: View {
    let summary: OrderSummary

    var body: some View {
        VStack(spacing: Spacing.s) {
            PriceRow(label: "Subtotal", amount: summary.subtotal)
            PriceRow(label: "Shipping", amount: summary.shipping, zeroText: "Free")
            PriceRow(label: "Tax", amount: summary.tax)
            Divider()
            PriceRow(label: "Total", amount: summary.total, isTotal: true)
        }
    }
}

#Preview {
    OrderSummaryCard(summary: OrderSummary(subtotal: 30)).cardStyle().padding()
}
