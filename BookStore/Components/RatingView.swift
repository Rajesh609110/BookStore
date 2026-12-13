import SwiftUI

struct RatingView: View {
    let rating: Double

    var body: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "star.fill").foregroundStyle(AppColor.rating)
            Text(rating, format: .number.precision(.fractionLength(1)))
                .typography(.caption)
                .foregroundStyle(AppColor.secondaryText)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rated \(rating.formatted(.number.precision(.fractionLength(1)))) out of 5")
    }
}

#Preview {
    RatingView(rating: 4.7)
}
