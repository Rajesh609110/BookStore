import Foundation

/// Typed destinations pushed onto a `NavigationStack`.
enum AppRoute: Hashable {
    case bookDetail(Book.ID)
    case category(String)
    case checkout
    case orderConfirmation(Order)
}
