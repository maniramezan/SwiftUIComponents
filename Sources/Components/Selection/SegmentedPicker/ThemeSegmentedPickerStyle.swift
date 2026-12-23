import SwiftUI

/// The appearance of a ``SegmentedPicker``.
///
/// Apply a style with `segmentedPickerStyle(_:)`. The picker owns layout, sizing, scrolling,
/// selection and accessibility; a style draws three things on top of that: the control around
/// the segments, the indicator behind the selected segment, and each segment's label. Segment
/// insets and the control's height come from `theme.controls` for the environment's
/// `controlSize`, whichever style is active.
///
/// A style is a `DynamicProperty`, so it can read the environment:
///
/// ```swift
/// struct OutlineSegmentedPickerStyle: ThemeSegmentedPickerStyle {
///     @Environment(\.designTheme) private var theme
///
///     func makeBody(configuration: Configuration) -> some View {
///         configuration.content
///             .clipShape(Capsule())
///             .overlay { Capsule().strokeBorder(theme.colors.border, lineWidth: theme.stroke.thin) }
///     }
///
///     func makeIndicator() -> some View {
///         Capsule().strokeBorder(theme.colors.primary, lineWidth: theme.stroke.regular)
///     }
///
///     func makeSegment(configuration: SegmentConfiguration) -> some View {
///         configuration.label
///             .font(theme.typography.control)
///             .foregroundStyle(configuration.isSelected ? theme.colors.primary : theme.colors.textPrimary)
///             .opacity(
///                 theme.controls.opacity(isEnabled: configuration.isEnabled, isPressed: configuration.isPressed)
///             )
///     }
/// }
/// ```
///
/// To change one part of a built-in style, store that style in a property and forward the other
/// requirements to it.
@MainActor
public protocol ThemeSegmentedPickerStyle: DynamicProperty {
    /// The view that draws the control around the segments.
    associatedtype Body: View
    /// The view drawn behind the selected segment.
    associatedtype Indicator: View
    /// The view that draws one segment's label.
    associatedtype Segment: View

    /// The properties of the picker passed to ``makeBody(configuration:)``.
    typealias Configuration = SegmentedPickerStyleConfiguration
    /// The properties of a segment passed to ``makeSegment(configuration:)``.
    typealias SegmentConfiguration = SegmentedPickerSegmentConfiguration

    /// Draws the control around the picker's segments, such as a track and its border.
    ///
    /// - Parameter configuration: The laid-out segments. Clip them to the control's shape.
    @ViewBuilder func makeBody(configuration: Configuration) -> Body

    /// Draws the indicator that sits behind the selected segment.
    ///
    /// The picker gives the view the selected segment's frame and moves it when the selection
    /// changes, so return a shape that fills the space it is offered. The picker draws no
    /// indicator while nothing is selected.
    @ViewBuilder func makeIndicator() -> Indicator

    /// Draws one segment's label.
    ///
    /// Set the font, color and state feedback here. The picker adds the insets, the minimum
    /// height and the touch area around the returned view.
    ///
    /// - Parameter configuration: The segment's label and state.
    @ViewBuilder func makeSegment(configuration: SegmentConfiguration) -> Segment
}
