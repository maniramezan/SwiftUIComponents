import DesignSystem
import SwiftUI

/// A ``SegmentedPicker`` style that fills the selected segment with the theme's primary color.
///
/// ```swift
/// SegmentedPicker(selection: $filter) {
///     Text("All").tag(Filter.all)
///     Text("Recent").tag(Filter.recent)
/// }
/// .segmentedPickerStyle(.prominent)
/// ```
public struct ProminentSegmentedPickerStyle: ThemeSegmentedPickerStyle {
    @Environment(\.designTheme) private var theme

    /// Creates the prominent segmented picker style.
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.content
            .modifier(SegmentedPickerTrack())
    }

    /// Draws a capsule filled with `theme.colors.primary`.
    public func makeIndicator() -> some View {
        Capsule(style: .continuous)
            .fill(theme.colors.primary)
    }

    /// Draws the label in `theme.typography.control`, using `theme.colors.onPrimary` while
    /// selected and `theme.colors.textPrimary` otherwise.
    public func makeSegment(configuration: SegmentConfiguration) -> some View {
        configuration.label
            .modifier(
                SegmentedPickerSegmentAppearance(
                    foreground: configuration.isSelected ? theme.colors.onPrimary : theme.colors.textPrimary,
                    isEnabled: configuration.isEnabled,
                    isPressed: configuration.isPressed
                )
            )
    }
}

public extension ThemeSegmentedPickerStyle where Self == ProminentSegmentedPickerStyle {
    /// A style that fills the selected segment with the theme's primary color.
    static var prominent: ProminentSegmentedPickerStyle { ProminentSegmentedPickerStyle() }
}
