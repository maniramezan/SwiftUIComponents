@testable import Components
import DesignSystem
import SwiftUI
import Testing

@Test("Controls components are constructible")
@MainActor
func controlsComponentsAreConstructible() {
    _ = Toggle("Enabled", isOn: .constant(true))
        .toggleStyle(ThemeToggleStyle())
    _ = SearchBar(text: .constant(""))
}

@Test("ThemeToggleStyle renders both the on and off capsule states")
@MainActor
func themeToggleStyleRendersBothStates() {
    renderForCoverage(
        Toggle("Enabled", isOn: .constant(true))
            .toggleStyle(ThemeToggleStyle())
    )
    renderForCoverage(
        Toggle("Disabled", isOn: .constant(false))
            .toggleStyle(ThemeToggleStyle())
    )
}
