import DesignSystem
import SwiftUI

/// The default ``SegmentedPicker`` style: a recessed capsule track with a soft tinted indicator
/// and the selected label in the theme's primary color.
///
/// Use ``ProminentSegmentedPickerStyle`` where the selection should stand out more.
public struct AutomaticSegmentedPickerStyle: ThemeSegmentedPickerStyle {
    @Environment(\.designTheme) private var theme

    /// Creates the default segmented picker style.
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.content
            .modifier(SegmentedPickerTrack())
    }

    /// Draws a capsule filled with `theme.colors.interactiveSubtle`.
    public func makeIndicator() -> some View {
        Capsule(style: .continuous)
            .fill(theme.colors.interactiveSubtle)
    }

    /// Draws the label in `theme.typography.control`, using `theme.colors.primary` while selected
    /// and `theme.colors.textPrimary` otherwise.
    public func makeSegment(configuration: SegmentConfiguration) -> some View {
        configuration.label
            .modifier(
                SegmentedPickerSegmentAppearance(
                    foreground: configuration.isSelected ? theme.colors.primary : theme.colors.textPrimary,
                    isEnabled: configuration.isEnabled,
                    isPressed: configuration.isPressed
                )
            )
    }
}

public extension ThemeSegmentedPickerStyle where Self == AutomaticSegmentedPickerStyle {
    /// The default style: a recessed track with a soft tinted indicator.
    static var automatic: AutomaticSegmentedPickerStyle { AutomaticSegmentedPickerStyle() }
}
