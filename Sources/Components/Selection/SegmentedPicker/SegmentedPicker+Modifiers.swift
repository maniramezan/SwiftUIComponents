import SwiftUI

extension EnvironmentValues {
    /// `nil` selects ``AutomaticSegmentedPickerStyle``. The default is `nil` rather than a style
    /// because `@Entry` evaluates its default expression on every read.
    @Entry var segmentedPickerStyle: (any ThemeSegmentedPickerStyle)?
    @Entry var segmentedPickerSizing: SegmentedPickerSizing = .intrinsic
    @Entry var segmentedPickerOverflow: SegmentedPickerOverflow = .scroll
}

extension ContainerValues {
    @Entry var segmentBadge: SegmentBadge?
    @Entry var isSegmentDisabled: Bool = false
}

public extension View {
    /// Sets the style of the segmented pickers in this view.
    ///
    /// The nearest modifier wins, so a picker can override a style set on its container.
    ///
    /// - Parameter style: The style to apply, such as `.automatic` or `.prominent`.
    func segmentedPickerStyle(_ style: some ThemeSegmentedPickerStyle) -> some View {
        environment(\.segmentedPickerStyle, style)
    }

    /// Sets how the segmented pickers in this view share width among their segments.
    ///
    /// - Parameter sizing: The sizing to apply. Pickers use `.intrinsic` when none is set.
    func segmentedPickerSizing(_ sizing: SegmentedPickerSizing) -> some View {
        environment(\.segmentedPickerSizing, sizing)
    }

    /// Sets what the segmented pickers in this view do when their segments need more width than
    /// is available.
    ///
    /// - Parameter overflow: The behavior to apply. Pickers use `.scroll` when none is set.
    func segmentedPickerOverflow(_ overflow: SegmentedPickerOverflow) -> some View {
        environment(\.segmentedPickerOverflow, overflow)
    }

    /// Shows a badge after this segment's label. Apply it to a segment inside a
    /// ``SegmentedPicker``; it has no effect elsewhere.
    ///
    /// - Parameter badge: The badge to show, or `nil` for none.
    func segmentBadge(_ badge: SegmentBadge?) -> some View {
        containerValue(\.segmentBadge, badge)
    }

    /// Prevents this segment from being selected while leaving the rest of its
    /// ``SegmentedPicker`` interactive. Use `disabled(_:)` on the picker to disable every segment.
    ///
    /// - Parameter isDisabled: Whether the segment is disabled. Defaults to `true`.
    func segmentDisabled(_ isDisabled: Bool = true) -> some View {
        containerValue(\.isSegmentDisabled, isDisabled)
    }
}
