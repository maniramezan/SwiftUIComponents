@testable import Components
import SwiftUI
import Testing

@Test("Navigation components are constructible")
@MainActor
func navigationComponentsAreConstructible() {
    _ = NavigationStack {
        Text("Content")
            .toolbar {
                DismissToolbarButton {}
                ConfirmToolbarButton(accessibilityLabel: "Save") {}
            }
    }
    let pages: [ConstructionPage] = [
        ConstructionPage(id: 0, title: "First"),
        ConstructionPage(id: 1, title: "Second"),
    ]
    let pageSelection: Binding<Int> = .constant(0)
    _ = TitledPageView(pages, selection: pageSelection, title: \ConstructionPage.title) { page in
        Text(page.title)
    }
}

private struct ConstructionPage: Identifiable {
    let id: Int
    let title: String
}
