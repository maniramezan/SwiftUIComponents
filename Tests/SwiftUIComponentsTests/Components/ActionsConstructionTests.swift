@testable import Components
import DesignSystem
import SwiftUI
import Testing

@Test("Actions components are constructible")
@MainActor
func actionsComponentsAreConstructible() {
    _ = ThemeButton("Continue") {}
    _ = Button("Continue") {}
        .buttonStyle(.theme(.secondary))
    _ = Button("Action") {}.designAdaptiveButtonStyle()
    _ = Button("Prominent") {}.designAdaptiveButtonStyle(prominent: true)
    _ = CompactActionButton(title: "Details", icon: "book") {}
    _ = CompactActionButton(title: "Share", icon: "globe") {}.disabled(true)
}

@Test("ThemeButtonStyle renders for every variant", arguments: ThemeButtonVariant.allCases)
@MainActor
func themeButtonStyleRenders(variant: ThemeButtonVariant) {
    renderForCoverage(
        Button("Continue") {}
            .buttonStyle(.theme(variant))
    )
    renderForCoverage(
        Button("Disabled") {}
            .buttonStyle(.theme)
            .disabled(true)
    )
}
