import SwiftUI

struct PrimaryButton: View {
    let title: String
    var systemImage: String?
    var isEnabled: Bool = true
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.s) {
                if isLoading {
                    ProgressView().tint(.white)
                } else if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Spacing.s + Spacing.xs)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: Radius.button))
        .disabled(!isEnabled || isLoading)
    }
}

#Preview {
    VStack {
        PrimaryButton(title: "Add to Cart", systemImage: "cart.badge.plus") {}
        PrimaryButton(title: "Placing order…", isLoading: true) {}
        PrimaryButton(title: "Out of Stock", isEnabled: false) {}
    }
    .padding()
}
