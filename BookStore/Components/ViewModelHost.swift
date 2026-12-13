import SwiftUI

/// Creates a view model once for the lifetime of the view's identity.
/// Without this, building a view model inside a parent's `body` would create
/// a fresh instance (and reset loaded state) every time the parent re-renders.
struct ViewModelHost<ViewModel: AnyObject, Content: View>: View {
    @State private var viewModel: ViewModel
    private let content: (ViewModel) -> Content

    init(make: @autoclosure () -> ViewModel, @ViewBuilder content: @escaping (ViewModel) -> Content) {
        _viewModel = State(initialValue: make())
        self.content = content
    }

    var body: some View {
        content(viewModel)
    }
}
