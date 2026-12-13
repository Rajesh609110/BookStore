import SwiftUI

/// Inline search field for screens that need one outside a navigation bar
/// (the Search screen itself uses the system `.searchable`).
struct SearchBar: View {
    @Binding var text: String
    var prompt: String = "Title or author"

    var body: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "magnifyingglass").foregroundStyle(AppColor.secondaryText)
            TextField(prompt, text: $text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(AppColor.secondaryText)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(Spacing.s + Spacing.xs)
        .background(AppColor.cardBackground, in: RoundedRectangle(cornerRadius: Radius.button))
    }
}

#Preview {
    @Previewable @State var text = "Dune"
    SearchBar(text: $text).padding()
}
