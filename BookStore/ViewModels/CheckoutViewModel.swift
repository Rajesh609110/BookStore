import Foundation

@MainActor
@Observable
final class CheckoutViewModel {
    enum AddressField: CaseIterable {
        case fullName, street, city, postalCode
    }

    /// Snapshot of the cart taken when checkout opened.
    let items: [CartItem]
    var address = ShippingAddress()
    var paymentMethod: PaymentMethod = .card
    var errorMessage: String?
    private(set) var isPlacingOrder = false
    private var showsValidation = false

    private let orderService: any OrderService
    private let persistence: any PersistenceService
    private let clearCart: () -> Void

    init(
        items: [CartItem],
        orderService: any OrderService,
        persistence: any PersistenceService,
        clearCart: @escaping () -> Void
    ) {
        self.items = items
        self.orderService = orderService
        self.persistence = persistence
        self.clearCart = clearCart
    }

    var summary: OrderSummary { OrderSummary(items: items) }

    var isAddressValid: Bool {
        AddressField.allCases.allSatisfy { validationError(for: $0) == nil }
    }

    /// Validation messages only appear after the first submit attempt.
    func error(for field: AddressField) -> String? {
        showsValidation ? validationError(for: field) : nil
    }

    /// Returns the placed order on success, or `nil` (with `errorMessage` or field errors set).
    func submit() async -> Order? {
        showsValidation = true
        guard isAddressValid, !isPlacingOrder else { return nil }
        guard !items.isEmpty else {
            errorMessage = OrderError.emptyCart.errorDescription
            return nil
        }

        isPlacingOrder = true
        defer { isPlacingOrder = false }
        do {
            let order = try await orderService.placeOrder(items: items, address: address, paymentMethod: paymentMethod)
            persistence.addOrder(order)
            clearCart()
            return order
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    private func validationError(for field: AddressField) -> String? {
        func isBlank(_ text: String) -> Bool {
            text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        switch field {
        case .fullName:
            return isBlank(address.fullName) ? "Enter your full name." : nil
        case .street:
            return isBlank(address.street) ? "Enter your street address." : nil
        case .city:
            return isBlank(address.city) ? "Enter your city." : nil
        case .postalCode:
            let digits = address.postalCode.filter { !$0.isWhitespace }
            return digits.count < 4 ? "Enter a valid postal code." : nil
        }
    }
}
