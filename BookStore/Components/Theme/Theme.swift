import SwiftUI

enum Spacing {
    static let xs: CGFloat = 4
    static let s: CGFloat = 8
    static let m: CGFloat = 16
    static let l: CGFloat = 24
    static let xl: CGFloat = 32
}

enum Radius {
    static let card: CGFloat = 12
    static let button: CGFloat = 12
}

enum AppColor {
    static let accent = Color.accentColor
    static let cardBackground = Color(.secondarySystemBackground)
    static let secondaryText = Color.secondary
    static let success = Color.green
    static let error = Color.red
    static let rating = Color.yellow
}

/// Maximum content width on large screens (iPad / landscape) so lines stay readable.
enum Layout {
    static let maxContentWidth: CGFloat = 1100
    static let sidePanelWidth: CGFloat = 340
}

extension View {
    /// Standard horizontal screen margin.
    func screenPadding() -> some View {
        padding(.horizontal, Spacing.m)
    }

    /// Centers content and caps its width on large screens.
    func readableContentWidth() -> some View {
        frame(maxWidth: Layout.maxContentWidth)
            .frame(maxWidth: .infinity)
    }

    /// Rounded surface used for grouped content.
    func cardStyle() -> some View {
        padding(Spacing.m)
            .background(AppColor.cardBackground, in: RoundedRectangle(cornerRadius: Radius.card))
    }
}
