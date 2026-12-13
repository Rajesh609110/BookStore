import Foundation

/// Pricing rules. Pure value type so it is trivially unit-testable.
struct OrderSummary: Hashable, Sendable, Codable {
    static let freeShippingThreshold = Decimal(35)
    static let flatShippingFee = Decimal(string: "4.99")!
    static let taxRate = Decimal(string: "0.08")!

    let subtotal: Decimal

    init(subtotal: Decimal) {
        self.subtotal = subtotal
    }

    init(items: [CartItem]) {
        self.init(subtotal: items.reduce(0) { $0 + $1.subtotal })
    }

    var shipping: Decimal {
        subtotal == 0 || subtotal >= Self.freeShippingThreshold ? 0 : Self.flatShippingFee
    }

    var tax: Decimal {
        var result = Decimal()
        var value = subtotal * Self.taxRate
        NSDecimalRound(&result, &value, 2, .plain)
        return result
    }

    var total: Decimal { subtotal + shipping + tax }
}
