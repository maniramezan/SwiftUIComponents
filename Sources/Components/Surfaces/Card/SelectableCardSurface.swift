import DesignSystem
import SwiftUI

/// Applies an interactive adaptive surface with a selection-state tint. See
/// `designSelectableCardSurface(isSelected:cornerRadius:)`.
struct SelectableCardSurface: ViewModifier {
    let isSelected: Bool
    let cornerRadius: CGFloat?
    @Environment(\.designTheme) private var theme

    @ViewBuilder
    func body(content: Content) -> some View {
        let radius = cornerRadius ?? theme.radius.oneAndHalfUnits
        let useCompatibility = Bundle.requiresDesignCompatibility
        if #available(iOS 26, macOS 26, *), !useCompatibility {
            content.glassEffect(
                Glass.regular
                    .tint(isSelected ? theme.colors.primary.opacity(0.18) : Color.secondary.opacity(0.08))
                    .interactive(),
                in: .rect(cornerRadius: radius)
            )
        } else {
            content
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: radius, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .stroke(
                            isSelected ? theme.colors.primary.opacity(0.5) : Color.clear,
                            lineWidth: theme.stroke.regular
                        )
                }
        }
    }
}

public extension View {
    /// Applies an interactive adaptive card surface with selection state.
    ///
    /// Uses a glass effect on iOS/macOS 26+ with an accent tint when selected, or an
    /// `ultraThinMaterial` with an accent outline on older systems and when the
    /// `UIDesignRequiresCompatibility` Info.plist key is `true`.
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
