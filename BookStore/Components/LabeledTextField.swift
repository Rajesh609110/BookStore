import SwiftUI

struct LabeledTextField: View {
    let title: String
    @Binding var text: String
    var error: String?
    var contentType: UITextContentType?
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            TextField(title, text: $text)
                .textContentType(contentType)
                .keyboardType(keyboard)
            if let error {
                Text(error)
                    .typography(.caption)
                    .foregroundStyle(AppColor.error)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    @Previewable @State var text = ""
    Form { LabeledTextField(title: "Full name", text: $text, error: "Enter your full name") }
}
