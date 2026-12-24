import SwiftUI

/// One segment of a ``SegmentedPicker``, resolved from a subview of its content.
struct SegmentedPickerSegment<SelectionValue: Hashable>: Identifiable {
    /// The caller's label.
    let subview: Subview
    /// The value the segment selects, or `nil` when the caller gave it no tag of the selection type.
    let tag: SelectionValue?
    let badge: SegmentBadge?
    /// Whether the caller marked the segment with `segmentDisabled(_:)`.
    let isDisabled: Bool

    var id: Subview.ID { subview.id }

    /// Whether the segment can be selected: it has a tag and is not disabled.
    var isEnabled: Bool { tag != nil && !isDisabled }

    init(_ subview: Subview) {
        self.subview = subview
        tag = subview.containerValues.tag(for: SelectionValue.self)
        badge = subview.containerValues.segmentBadge
        isDisabled = subview.containerValues.isSegmentDisabled
    }
}

/// What a ``SegmentedPicker`` reports about its content. Compared between updates so each
/// problem is logged once when it appears, not on every body evaluation.
struct SegmentedPickerDiagnostics: Hashable, Sendable {
    let segmentCount: Int
    let untaggedCount: Int
    let hasSelectedSegment: Bool
}
