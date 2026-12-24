import DesignSystem
import SwiftUI

public extension View {
    /// Applies the theme's rounded card fill.
    ///
    /// ```swift
    /// Text("Card content")
    ///     .padding()
    ///     .designCardSurface()
    /// ```
    ///
    /// - Parameter showStroke: Whether to draw a hairline border. Defaults to `true`.
    func designCardSurface(showStroke: Bool = true) -> some View {
        modifier(CardSurface(showStroke: showStroke))
    }

    /// Applies the theme's capsule fill and matching foreground color.
    ///
    /// ```swift
    /// Text("Tag")
    ///     .designPillMetrics()
    ///     .designCapsuleSurface(isSelected: true)
    /// ```
    ///
    /// - Parameter isSelected: Whether to use the selected colors. Defaults to `false`.
    func designCapsuleSurface(isSelected: Bool = false) -> some View {
        modifier(CapsuleSurface(isSelected: isSelected))
    }

    /// Applies the theme's input field fill and hairline border.
    ///
    /// ```swift
    /// TextField("Email", text: $email)
    ///     .padding()
    ///     .designInputSurface()
    /// ```
    func designInputSurface() -> some View {
        modifier(InputSurface())
    }
}

#Preview("Design Surface Modifiers") {
    PreviewContent { theme in
        VStack(spacing: theme.spacing.oneAndHalfUnits) {
            Text("Card")
                .padding(theme.spacing.twoUnits)
                .designCardSurface()
            Text("Capsule")
                .padding(.horizontal, theme.spacing.twoUnits)
                .padding(.vertical, theme.spacing.oneUnit)
                .designCapsuleSurface()
            Text("Input")
                .padding(theme.spacing.twoUnits)
                .designInputSurface()
        }
        .padding(theme.spacing.twoUnits)
    }
}
