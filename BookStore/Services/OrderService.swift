import Foundation

/// Submits an order to the backend.
protocol OrderService: Sendable {
    func placeOrder(items: [CartItem], address: ShippingAddress, paymentMethod: PaymentMethod) async throws -> Order
}

enum OrderError: Error, LocalizedError {
    case emptyCart

    var errorDescription: String? {
        switch self {
        case .emptyCart: "Your cart is empty."
        }
    }
}

/// Simulates a payment/order backend.
struct MockOrderService: OrderService {
    var latency: Duration = .milliseconds(900)

    func placeOrder(
        items: [CartItem],
        address: ShippingAddress,
        paymentMethod: PaymentMethod
    ) async throws -> Order {
        try await Task.sleep(for: latency)
        return Order(
            id: "BK-\(Int.random(in: 100_000...999_999))",
            items: items,
            address: address,
            paymentMethod: paymentMethod,
            summary: OrderSummary(items: items),
            placedAt: .now
        )
    }
}
