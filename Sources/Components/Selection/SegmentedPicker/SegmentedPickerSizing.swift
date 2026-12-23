/// How a ``SegmentedPicker`` shares width among its segments.
///
/// Set it with `segmentedPickerSizing(_:)`. What happens when the segments need more width than
/// the picker has is decided by ``SegmentedPickerOverflow``.
public enum SegmentedPickerSizing: Sendable, Hashable, CaseIterable {
    /// Each segment is as wide as its label, and the picker is as wide as its segments.
    case intrinsic
    /// Every segment is as wide as the widest one, and together they fill the available width.
    ///
    /// The segments fit only while the available width holds the widest label once per segment.
    case equal
    /// Segments fill the available width, each in proportion to the width of its label.
    case proportional
}
