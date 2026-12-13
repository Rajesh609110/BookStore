# BookStore

SwiftUI eCommerce bookstore. iOS 18+ (uses the `Tab` API), iPhone + iPad, MVVM, mock data.

## Generate & run
```sh
brew install xcodegen
xcodegen generate && open BookStore.xcodeproj
```
Test: `xcodebuild test -project BookStore.xcodeproj -scheme BookStore -destination 'platform=iOS Simulator,name=iPhone 17'`

## Features
Home (featured carousel, categories, all books) · Category listing · Debounced search · Book detail ·
Cart (quantity stepper, stock clamping, persisted across launches) · Checkout (validation, payment method) ·
Order confirmation · Profile (order history).

## Structure
```
BookStore/
├── project.yml                      XcodeGen spec (the .xcodeproj is generated, not committed)
└── BookStore/
    ├── App/
    │   ├── BookStoreApp.swift       @main
    │   ├── RootView.swift           TabView: Home / Search / Cart / Profile
    │   ├── DependencyContainer.swift  composition root + view model factories
    │   └── Navigation/              AppRoute, Router, AppNavigationStack, route -> screen
    ├── Models/                      Book, Category, CartItem, Order, OrderSummary (pricing), Decimal+Currency
    ├── Views/                       Home, Categories, Search, BookDetails, Cart, Checkout, Profile
    ├── ViewModels/                  one @Observable view model per screen, plus LoadState
    ├── Services/
    │   ├── BookService.swift        protocol + MockBookService
    │   ├── OrderService.swift       protocol + MockOrderService
    │   ├── PersistenceService.swift protocol + UserDefaults / in-memory implementations
    │   ├── MockData.swift
    │   └── Networking/              APIClient, Endpoint (ready for a real backend)
    ├── Components/                  BookCard, CategoryCard, SearchBar, FeaturedBookCard, QuantityStepper, ...
    │   └── Theme/                   Spacing, Radius, AppColor, Layout, Typography
    ├── Resources/Assets.xcassets
    └── Tests/BookStoreTests/
```

## Rules
- Views render state and forward intent. View models own the rules (cart limits, checkout validation).
- Views and view models depend on service protocols. Only `DependencyContainer` knows concrete types.
- `ViewModelHost` keeps a view model alive across parent re-renders.
- `PersistenceService` is main-actor isolated: only view models call it, so no locking is needed.
- Adaptive layout: `horizontalSizeClass` switches cart, checkout and detail between stacked (iPhone) and
  side-panel (iPad) layouts; grids use `.adaptive` columns; `readableContentWidth()` caps width on large screens.
- Replacing mocks: implement `BookService` / `OrderService` on top of `APIClient` and change `DependencyContainer.live()`.
