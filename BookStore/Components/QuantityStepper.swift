import SwiftUI

struct QuantityStepper: View {
    let quantity: Int
    let range: ClosedRange<Int>
    let onChange: (Int) -> Void

    var body: some View {
        HStack(spacing: Spacing.s) {
            Button { onChange(quantity - 1) } label: {
                Image(systemName: quantity <= range.lowerBound ? "trash" : "minus")
                    .frame(width: 32, height: 32)
            }
            Text("\(quantity)")
                .typography(.subheadline)
                .monospacedDigit()
                .frame(minWidth: 24)
            Button { onChange(quantity + 1) } label: {
                Image(systemName: "plus").frame(width: 32, height: 32)
            }
            .disabled(quantity >= range.upperBound)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.circle)
        .controlSize(.small)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Quantity")
        .accessibilityValue("\(quantity)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment where quantity < range.upperBound: onChange(quantity + 1)
            case .decrement: onChange(quantity - 1)
            default: break
            }
        }
    }
}

#Preview {
    QuantityStepper(quantity: 2, range: 1...5) { _ in }
}
