@testable import Components
import SwiftUI
import Testing

@Test("Selection components are constructible")
@MainActor
func selectionComponentsAreConstructible() {
    _ = PillChip("All", isSelected: true) {}
    _ = Text("Pill").designPillMetrics()
    _ = Text("Pill Custom").designPillMetrics(horizontalPadding: 10)
}
