@testable import Components
import DesignSystem
import SwiftUI
import Testing

@Test("Actions components are constructible")
@MainActor
func actionsComponentsAreConstructible() {
    _ = ThemeButton("Continue") {}
    _ = Button("Continue") {}
        .buttonStyle(ThemeButtonStyle(role: .secondary))
    _ = Button("Action") {}.designAdaptiveButtonStyle()
    _ = Button("Prominent") {}.designAdaptiveButtonStyle(prominent: true)
    _ = CompactActionButton(title: "Details", icon: "book") {}
    _ = CompactActionButton(title: "Share", icon: "globe", isDisabled: true) {}
}

@Test("ThemeButtonStyle renders for every role")
@MainActor
func themeButtonStyleRenders() {
    for role in [ThemeButtonRole.primary, .secondary, .tertiary, .destructive] {
        renderForCoverage(
            Button("Continue") {}
                .buttonStyle(ThemeButtonStyle(role: role))
        )
    }
    renderForCoverage(
        Button("Disabled") {}
            .buttonStyle(ThemeButtonStyle())
            .disabled(true)
    )
}
