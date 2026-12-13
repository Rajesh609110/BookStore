import SwiftUI

/// Single source of truth for text styles. Every style is built on a Dynamic Type
/// text style, so it scales with the user's accessibility settings.
enum Typography {
    case largeTitle
    case title
    case headline
    case subheadline
    case body
    case caption
    case overline
    case price

    var font: Font {
        switch self {
        case .largeTitle: .system(.largeTitle, design: .serif, weight: .bold)
        case .title: .system(.title2, design: .serif, weight: .bold)
        case .headline: .system(.headline, design: .serif, weight: .semibold)
        case .subheadline: .subheadline
        case .body: .body
        case .caption: .caption
        case .overline: .caption2.weight(.semibold)
        case .price: .system(.title3, design: .rounded, weight: .semibold)
        }
    }
}

extension View {
    func typography(_ style: Typography) -> some View {
        font(style.font)
    }
}
