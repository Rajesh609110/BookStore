import XCTest
@testable import BookStore

// MARK: - Test doubles

/// Book service whose failures and latency are controlled by the test.
struct StubBookService: BookService {
    var books: [Book] = MockData.books
    var error: Error?
    var delay: Duration = .zero

    private func respond<T>(_ value: T) async throws -> T {
        if delay > .zero { try await Task.sleep(for: delay) }
        if let error { throw error }
        return value
    }

    func featuredBooks() async throws -> [Book] { try await respond(books) }
    func categories() async throws -> [BookStore.Category] { try await respond([]) }
    func books(inCategory category: String?) async throws -> [Book] {
        try await respond(category.map { c in books.filter { $0.category == c } } ?? books)
    }
    func searchBooks(matching query: String) async throws -> [Book] {
        try await respond(books.filter { $0.title.localizedCaseInsensitiveContains(query) })
    }
    func book(id: Book.ID) async throws -> Book {
        guard let book = books.first(where: { $0.id == id }) else { throw BookServiceError.notFound }
        return try await respond(book)
    }
}

struct TestError: Error, LocalizedError {
    var errorDescription: String? { "boom" }
}

/// Looks books up by id so tests don't depend on array positions.
enum Fixture {
    static func book(_ id: String) -> Book { MockData.books.first { $0.id == id }! }
    static let inStock = book("1")          // stock 12
    static let lowStock = book("2")         // stock 5
    static let outOfStock = book("4")       // stock 0
}

// MARK: - Models

final class OrderSummaryTests: XCTestCase {
    func testShippingChargedBelowThreshold() {
        let summary = OrderSummary(subtotal: 20)
        XCTAssertEqual(summary.shipping, Decimal(string: "4.99"))
        XCTAssertEqual(summary.tax, Decimal(string: "1.60"))
        XCTAssertEqual(summary.total, Decimal(string: "26.59"))
    }

    func testFreeShippingAtThreshold() {
        XCTAssertEqual(OrderSummary(subtotal: 35).shipping, 0)
    }

    func testEmptyCartHasNoCharges() {
        XCTAssertEqual(OrderSummary(subtotal: 0).total, 0)
    }
}

// MARK: - Services

final class BookServiceTests: XCTestCase {
    private let service = MockBookService(latency: .zero)

    func testSearchMatchesAuthorCaseInsensitive() async throws {
        let results = try await service.searchBooks(matching: "tolkien")
        XCTAssertEqual(results.map(\.id), ["6"])
    }

    func testCategoriesAreGroupedAndSorted() async throws {
        let categories = try await service.categories()
        XCTAssertEqual(categories.map(\.name), categories.map(\.name).sorted())
        XCTAssertEqual(categories.reduce(0) { $0 + $1.bookCount }, MockData.books.count)
    }

    func testBooksFilteredByCategory() async throws {
        let books = try await service.books(inCategory: "Science")
        XCTAssertEqual(books.count, 2)
        XCTAssertTrue(books.allSatisfy { $0.category == "Science" })
    }

    func testFeaturedBooksAreTopRated() async throws {
        let featured = try await service.featuredBooks()
        XCTAssertFalse(featured.isEmpty)
        XCTAssertTrue(featured.allSatisfy { $0.rating >= 4.7 })
    }

    func testUnknownBookThrowsNotFound() async {
        do {
            _ = try await service.book(id: "does-not-exist")
            XCTFail("Expected an error")
        } catch {
            XCTAssertEqual(error as? BookServiceError, .notFound)
        }
    }
}

@MainActor
final class PersistenceServiceTests: XCTestCase {
    private var suiteName = ""

    private func makeDefaults() -> UserDefaults {
        suiteName = "bookstore.tests.\(UUID().uuidString)"
        return UserDefaults(suiteName: suiteName)!
    }

    override func tearDown() async throws {
        UserDefaults().removePersistentDomain(forName: suiteName)
    }

    func testCartRoundTrips() {
        let service = UserDefaultsPersistenceService(defaults: makeDefaults())
        let items = [CartItem(book: Fixture.inStock, quantity: 3)]
        service.saveCart(items)
        XCTAssertEqual(service.loadCart(), items)
    }

    func testCorruptPayloadFallsBackToEmpty() {
        let defaults = makeDefaults()
        defaults.set(Data("not json".utf8), forKey: "bookstore.cart.v1")
        XCTAssertEqual(UserDefaultsPersistenceService(defaults: defaults).loadCart(), [])
    }

    func testOrdersAreStoredNewestFirst() {
        let service = InMemoryPersistenceService()
        func order(_ id: String) -> Order {
            Order(id: id, items: [], address: ShippingAddress(), paymentMethod: .card,
                  summary: OrderSummary(subtotal: 0), placedAt: .now)
        }
        service.addOrder(order("A"))
        service.addOrder(order("B"))
        XCTAssertEqual(service.loadOrders().map(\.id), ["B", "A"])
    }
}

// MARK: - View models

@MainActor
final class CartViewModelTests: XCTestCase {
    private func makeViewModel(persistence: InMemoryPersistenceService? = nil) -> CartViewModel {
        CartViewModel(persistence: persistence ?? InMemoryPersistenceService())
    }

    func testAddingSameBookTwiceIncrementsQuantity() {
        let viewModel = makeViewModel()
        viewModel.add(Fixture.inStock)
        viewModel.add(Fixture.inStock)
        XCTAssertEqual(viewModel.totalQuantity, 2)
        XCTAssertEqual(viewModel.summary.subtotal, Fixture.inStock.price * 2)
    }

    func testOutOfStockBookIsNotAdded() {
        let viewModel = makeViewModel()
        viewModel.add(Fixture.outOfStock)
        XCTAssertTrue(viewModel.items.isEmpty)
    }

    func testQuantityIsClampedToStock() {
        let viewModel = makeViewModel()
        viewModel.add(Fixture.lowStock)
        viewModel.setQuantity(99, forBookID: Fixture.lowStock.id)
        XCTAssertEqual(viewModel.quantity(of: Fixture.lowStock.id), Fixture.lowStock.stock)
    }

    func testZeroQuantityRemovesItem() {
        let viewModel = makeViewModel()
        viewModel.add(Fixture.inStock)
        viewModel.setQuantity(0, forBookID: Fixture.inStock.id)
        XCTAssertTrue(viewModel.items.isEmpty)
    }

    func testRemoveAtOffsetsAndClear() {
        let viewModel = makeViewModel()
        viewModel.add(Fixture.inStock)
        viewModel.add(Fixture.lowStock)
        viewModel.remove(atOffsets: IndexSet(integer: 0))
        XCTAssertEqual(viewModel.items.map(\.id), [Fixture.lowStock.id])
        viewModel.clear()
        XCTAssertTrue(viewModel.items.isEmpty)
    }

    func testChangesArePersistedAndRestored() {
        let persistence = InMemoryPersistenceService()
        let first = makeViewModel(persistence: persistence)
        first.add(Fixture.inStock)
        first.add(Fixture.inStock)

        let relaunched = makeViewModel(persistence: persistence)
        XCTAssertEqual(relaunched.quantity(of: Fixture.inStock.id), 2)
    }
}

@MainActor
final class CheckoutViewModelTests: XCTestCase {
    private func makeViewModel(
        items: [CartItem] = [CartItem(book: Fixture.inStock, quantity: 1)],
        persistence: InMemoryPersistenceService? = nil,
        clearCart: @escaping () -> Void = {}
    ) -> CheckoutViewModel {
        CheckoutViewModel(
            items: items,
            orderService: MockOrderService(latency: .zero),
            persistence: persistence ?? InMemoryPersistenceService(),
            clearCart: clearCart
        )
    }

    private func fillAddress(_ viewModel: CheckoutViewModel) {
        viewModel.address = ShippingAddress(
            fullName: "Ada Lovelace", street: "1 Analytical Way", city: "London", postalCode: "12345"
        )
    }

    func testInvalidAddressBlocksSubmitAndShowsErrors() async {
        let viewModel = makeViewModel()
        XCTAssertNil(viewModel.error(for: .fullName), "Errors stay hidden until first submit")
        let order = await viewModel.submit()
        XCTAssertNil(order)
        XCTAssertNotNil(viewModel.error(for: .fullName))
        XCTAssertNotNil(viewModel.error(for: .postalCode))
    }

    func testValidSubmitPlacesOrderSavesItAndClearsCart() async {
        var cleared = false
        let persistence = InMemoryPersistenceService()
        let viewModel = makeViewModel(persistence: persistence) { cleared = true }
        fillAddress(viewModel)
        let order = await viewModel.submit()
        XCTAssertNotNil(order)
        XCTAssertTrue(cleared)
        XCTAssertEqual(persistence.loadOrders().map(\.id), [order?.id])
    }

    func testEmptyCartFailsWithMessage() async {
        let viewModel = makeViewModel(items: [])
        fillAddress(viewModel)
        let order = await viewModel.submit()
        XCTAssertNil(order)
        XCTAssertEqual(viewModel.errorMessage, OrderError.emptyCart.errorDescription)
    }
}

@MainActor
final class SearchViewModelTests: XCTestCase {
    private func makeViewModel(service: StubBookService = StubBookService()) -> SearchViewModel {
        SearchViewModel(service: service, debounce: .milliseconds(20))
    }

    func testBlankQueryStaysIdle() async {
        let viewModel = makeViewModel()
        viewModel.query = "   "
        viewModel.queryChanged()
        await viewModel.waitForSearch()
        guard case .idle = viewModel.state else { return XCTFail("Expected idle") }
    }

    func testQueryLoadsResults() async {
        let viewModel = makeViewModel()
        viewModel.query = "dune"
        viewModel.queryChanged()
        await viewModel.waitForSearch()
        XCTAssertEqual(viewModel.state.value?.map(\.title), ["Dune"])
    }

    func testRapidTypingOnlySearchesForLatestQuery() async {
        let viewModel = makeViewModel()
        viewModel.query = "gone"
        viewModel.queryChanged()
        viewModel.query = "dune"
        viewModel.queryChanged()
        await viewModel.waitForSearch()
        XCTAssertEqual(viewModel.state.value?.map(\.title), ["Dune"])
    }

    func testFailureIsSurfaced() async {
        let viewModel = makeViewModel(service: StubBookService(error: TestError()))
        viewModel.query = "dune"
        viewModel.queryChanged()
        await viewModel.waitForSearch()
        guard case .failed(let message) = viewModel.state else { return XCTFail("Expected failure") }
        XCTAssertEqual(message, "boom")
    }

    func testClearingQueryCancelsPendingSearch() async {
        let viewModel = makeViewModel(service: StubBookService(delay: .milliseconds(200)))
        viewModel.query = "dune"
        viewModel.queryChanged()
        viewModel.query = ""
        viewModel.queryChanged()
        await viewModel.waitForSearch()
        guard case .idle = viewModel.state else { return XCTFail("Expected idle") }
    }
}

@MainActor
final class LoadingViewModelTests: XCTestCase {
    func testHomeLoadsAllSections() async {
        let viewModel = HomeViewModel(service: MockBookService(latency: .zero))
        await viewModel.load()
        let content = viewModel.state.value
        XCTAssertFalse(content?.featured.isEmpty ?? true)
        XCTAssertFalse(content?.categories.isEmpty ?? true)
        XCTAssertEqual(content?.allBooks.count, MockData.books.count)
    }

    func testHomeFailureShowsErrorWhenNothingLoaded() async {
        let viewModel = HomeViewModel(service: StubBookService(error: TestError()))
        await viewModel.load()
        guard case .failed(let message) = viewModel.state else { return XCTFail("Expected failure") }
        XCTAssertEqual(message, "boom")
    }

    func testBookDetailLoadsAndFailsForUnknownID() async {
        let service = MockBookService(latency: .zero)
        let found = BookDetailViewModel(bookID: "3", service: service)
        await found.load()
        XCTAssertEqual(found.state.value?.title, "Dune")

        let missing = BookDetailViewModel(bookID: "nope", service: service)
        await missing.load()
        guard case .failed = missing.state else { return XCTFail("Expected failure") }
    }

    func testCategoryBooksLoadsOnlyThatCategory() async {
        let viewModel = CategoryBooksViewModel(category: "Mystery", service: MockBookService(latency: .zero))
        await viewModel.load()
        XCTAssertEqual(viewModel.state.value?.count, 2)
        XCTAssertTrue(viewModel.state.value?.allSatisfy { $0.category == "Mystery" } ?? false)
    }

    func testProfileReloadsOrdersFromPersistence() {
        let persistence = InMemoryPersistenceService()
        let viewModel = ProfileViewModel(persistence: persistence)
        XCTAssertTrue(viewModel.orders.isEmpty)
        persistence.addOrder(Order(
            id: "A", items: [CartItem(book: Fixture.inStock, quantity: 1)], address: ShippingAddress(),
            paymentMethod: .card, summary: OrderSummary(subtotal: 10), placedAt: .now
        ))
        viewModel.reload()
        XCTAssertEqual(viewModel.orders.map(\.id), ["A"])
        XCTAssertEqual(viewModel.totalSpent, OrderSummary(subtotal: 10).total)
    }
}

@MainActor
final class RouterTests: XCTestCase {
    func testPushReplaceAndPopToRoot() {
        let router = Router()
        router.push(.checkout)
        router.push(.category("Fiction"))
        XCTAssertEqual(router.path.count, 2)
        router.replaceStack(with: .checkout)
        XCTAssertEqual(router.path.count, 1)
        router.popToRoot()
        XCTAssertEqual(router.path.count, 0)
    }
}
