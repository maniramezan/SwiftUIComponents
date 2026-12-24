import SwiftUI

/// Stored once: `@Entry` evaluates its default expression on every read, and a theme allocates.
private let defaultTheme: any Theme = DefaultTheme()

extension EnvironmentValues {
    /// Design theme used by shared components.
    @Entry public var designTheme: any Theme = defaultTheme
}

public extension View {
    /// Injects a design theme for this view hierarchy.
    func designTheme(_ theme: any Theme) -> some View {
        environment(\.designTheme, theme)
    }
}
