import SwiftUI

struct CheckoutView: View {
    @Bindable var viewModel: CheckoutViewModel
    @Environment(Router.self) private var router
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        Group {
            if sizeClass == .regular {
                regularLayout
            } else {
                compactLayout
            }
        }
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Couldn't place order", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: iPhone: one scrolling form with the summary and button at the bottom

    private var compactLayout: some View {
        Form {
            addressSection
            paymentSection
            itemsSection
            Section("Order Summary") { OrderSummaryCard(summary: viewModel.summary) }
        }
        .safeAreaInset(edge: .bottom) {
            placeOrderButton
                .padding(Spacing.m)
                .background(.bar)
        }
    }

    // MARK: iPad: form on the left, sticky summary on the right

    private var regularLayout: some View {
        HStack(alignment: .top, spacing: Spacing.l) {
            Form {
                addressSection
                paymentSection
                itemsSection
            }
            VStack(spacing: Spacing.m) {
                SectionHeader(title: "Order Summary")
                OrderSummaryCard(summary: viewModel.summary)
                placeOrderButton
            }
            .cardStyle()
            .frame(width: Layout.sidePanelWidth)
        }
        .padding(Spacing.m)
        .readableContentWidth()
    }

    // MARK: Sections

    private var addressSection: some View {
        Section("Shipping Address") {
            LabeledTextField(title: "Full name", text: $viewModel.address.fullName,
                             error: viewModel.error(for: .fullName), contentType: .name)
            LabeledTextField(title: "Street address", text: $viewModel.address.street,
                             error: viewModel.error(for: .street), contentType: .fullStreetAddress)
            LabeledTextField(title: "City", text: $viewModel.address.city,
                             error: viewModel.error(for: .city), contentType: .addressCity)
            LabeledTextField(title: "Postal code", text: $viewModel.address.postalCode,
                             error: viewModel.error(for: .postalCode), contentType: .postalCode,
                             keyboard: .numbersAndPunctuation)
        }
    }

    private var paymentSection: some View {
        Section("Payment") {
            Picker("Payment method", selection: $viewModel.paymentMethod) {
                ForEach(PaymentMethod.allCases) { method in
                    Label(method.title, systemImage: method.symbolName).tag(method)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        }
    }

    private var itemsSection: some View {
        Section("Items (\(viewModel.items.count))") {
            ForEach(viewModel.items) { item in
                HStack {
                    Text("\(item.quantity)×").foregroundStyle(AppColor.secondaryText)
                    Text(item.book.title).lineLimit(1)
                    Spacer()
                    Text(item.subtotal.currencyString).monospacedDigit()
                }
                .typography(.subheadline)
            }
        }
    }

    private var placeOrderButton: some View {
        PrimaryButton(
            title: "Place Order · \(viewModel.summary.total.currencyString)",
            systemImage: "lock.fill",
            isLoading: viewModel.isPlacingOrder
        ) {
            Task {
                if let order = await viewModel.submit() {
                    router.replaceStack(with: .orderConfirmation(order))
                }
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

/// Presentation-only mapping for the domain `PaymentMethod`.
extension PaymentMethod {
    var title: String {
        switch self {
        case .card: "Credit / Debit Card"
        case .applePay: "Apple Pay"
        case .cashOnDelivery: "Cash on Delivery"
        }
    }

    var symbolName: String {
        switch self {
        case .card: "creditcard"
        case .applePay: "apple.logo"
        case .cashOnDelivery: "banknote"
        }
    }
}
