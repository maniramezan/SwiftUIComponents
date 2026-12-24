import DesignSystem
import SwiftUI

/// Applies an interactive adaptive surface that marks its selection state. See
/// `designSelectableCardSurface(isSelected:cornerRadius:)`.
struct SelectableCardSurface: ViewModifier {
    let isSelected: Bool
    let cornerRadius: CGFloat?
    @Environment(\.designTheme) private var theme

    func body(content: Content) -> some View {
        let radius = cornerRadius ?? theme.radius.oneAndHalfUnits
        content
            .modifier(
                AdaptiveSurface(
                    tint: isSelected ? theme.colors.interactiveSubtle : nil, interactive: true,
                    cornerRadius: radius, shape: .roundedRectangle,
                    fallbackBorderColor: nil, fallbackBorderWidth: nil
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(isSelected ? theme.colors.primary : .clear, lineWidth: theme.stroke.regular)
                    .allowsHitTesting(false)
            }
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

public extension View {
    /// Applies an interactive adaptive card surface with selection state.
    ///
    /// Draws the same glass or material as `designAdaptiveSurface`, including its Reduce
    /// Transparency and `UIDesignRequiresCompatibility` behavior. A selected card adds an
    /// outline in `theme.colors.primary`, tints supported glass with
    /// `theme.colors.interactiveSubtle`, and carries the selected accessibility trait.
    ///
    /// ```swift
    /// Text("Option A")
    ///     .padding()
    ///     .designSelectableCardSurface(isSelected: selectedOption == .a)
    /// ```
    ///
    /// - Parameters:
    ///   - isSelected: Whether the card should render with the selected accent treatment.
    ///   - cornerRadius: Optional corner radius override; defaults to the active theme radius.
    func designSelectableCardSurface(isSelected: Bool, cornerRadius: CGFloat? = nil) -> some View {
        modifier(SelectableCardSurface(isSelected: isSelected, cornerRadius: cornerRadius))
    }
}

#Preview("Selectable Card Surface") {
    PreviewContent { theme in
        HStack(spacing: theme.spacing.oneAndHalfUnits) {
            Text("Unselected")
                .padding(theme.spacing.twoUnits)
                .designSelectableCardSurface(isSelected: false)
            Text("Selected")
                .padding(theme.spacing.twoUnits)
                .designSelectableCardSurface(isSelected: true)
        }
        .padding(theme.spacing.twoUnits)
        .background(Color.teal.gradient)
    }
}
