/// What a ``SegmentedPicker`` does when its segments need more width than it has.
///
/// Set it with `segmentedPickerOverflow(_:)`.
public enum SegmentedPickerOverflow: Sendable, Hashable, CaseIterable {
    /// Keep every segment at the width its ``SegmentedPickerSizing`` asks for and scroll
    /// horizontally. An end fades while segments are clipped beyond it, and the selected segment
    /// is scrolled into view. Scrolling never changes the selection.
    case scroll
    /// Shrink the segments to the available width and truncate their labels. Suits a few short
    /// labels; many segments leave too little room to read any of them.
    case truncate
}
