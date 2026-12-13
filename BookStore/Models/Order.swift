import Foundation

struct ShippingAddress: Hashable, Sendable, Codable {
    var fullName: String = ""
    var street: String = ""
    var city: String = ""
    var postalCode: String = ""
}

enum PaymentMethod: String, CaseIterable, Identifiable, Hashable, Sendable, Codable {
    case card
    case applePay
    case cashOnDelivery

    var id: String { rawValue }
}

struct Order: Identifiable, Hashable, Sendable, Codable {
    let id: String
    let items: [CartItem]
    let address: ShippingAddress
    let paymentMethod: PaymentMethod
    let summary: OrderSummary
    let placedAt: Date
}
