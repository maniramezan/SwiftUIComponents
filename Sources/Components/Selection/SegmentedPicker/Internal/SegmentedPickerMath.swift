import DesignSystem
import SwiftUI

/// Pure sizing and navigation decisions for ``SegmentedPicker``, kept outside the views so they
/// can be tested without rendering.
enum SegmentedPickerMath {

    /// The width of each segment.
    ///
    /// With no width to fill, every sizing returns the widths it would like: the ideal widths, or
    /// the widest ideal width repeated for ``SegmentedPickerSizing/equal``. `ViewThatFits` reads
    /// that answer to decide whether the segments fit, so equal sizing is judged on the widest
    /// segment times the number of segments, not on the sum of the labels.
    ///
    /// With a width to fill, `.intrinsic` keeps its ideal widths while they fit and otherwise
    /// shrinks them in proportion; `.equal` and `.proportional` always fill the width exactly.
    ///
    /// - Parameters:
    ///   - idealWidths: Each segment's ideal width, in order.
    ///   - availableWidth: The width to fill, or `nil` or a non-finite value for no limit.
    ///   - spacing: The gap between adjacent segments.
    ///   - sizing: How width is shared.
    /// - Returns: One width per segment.
    nonisolated static func widths(
        idealWidths: [CGFloat],
        availableWidth: CGFloat?,
        spacing: CGFloat,
        sizing: SegmentedPickerSizing
    ) -> [CGFloat] {
        guard let widest = idealWidths.max() else { return [] }
        let preferred = sizing == .equal ? idealWidths.map { _ in widest } : idealWidths
        let preferredTotal = preferred.reduce(0, +)
        guard let availableWidth, availableWidth.isFinite, preferredTotal > 0 else { return preferred }
        let room = max(0, availableWidth - spacing * CGFloat(idealWidths.count - 1))
        if sizing == .intrinsic, preferredTotal <= room { return preferred }
        let scale = room / preferredTotal
        return preferred.map { $0 * scale }
    }

    /// The width taken by `widths` laid out with `spacing` between them.
    nonisolated static func totalWidth(_ widths: [CGFloat], spacing: CGFloat) -> CGFloat {
        widths.reduce(0, +) + spacing * CGFloat(max(0, widths.count - 1))
    }

    /// The segment an arrow key moves to.
    ///
    /// Movement starts from `index` and skips segments that cannot be selected. It stops at the
    /// ends instead of wrapping. With no starting segment, moving forward lands on the first
    /// selectable segment and moving backward on the last.
    ///
    /// - Parameters:
    ///   - index: The focused or selected segment, or `nil` when there is none.
    ///   - isSelectable: Whether each segment can be selected, in order.
    ///   - isForward: `true` to move toward the last segment.
    /// - Returns: The destination, or `nil` when there is nowhere to move.
    nonisolated static func keyboardDestination(
        from index: Int?,
        isSelectable: [Bool],
        isForward: Bool
    ) -> Int? {
        let candidates: [Int]
        if let index {
            candidates =
                isForward
                ? Array(isSelectable.indices.dropFirst(index + 1))
                : Array(isSelectable.indices.prefix(max(0, index)).reversed())
        } else {
            candidates = isForward ? Array(isSelectable.indices) : Array(isSelectable.indices.reversed())
        }
        return candidates.first { isSelectable[$0] }
    }

    /// Whether an arrow key moves toward the last segment. The right arrow does in left-to-right
    /// layouts and the left arrow does in right-to-left layouts, so an arrow always moves the
    /// selection the way it points.
    ///
    /// - Parameters:
    ///   - isRightArrow: `true` for the right arrow key, `false` for the left.
    ///   - layoutDirection: The picker's layout direction.
    nonisolated static func movesForward(isRightArrow: Bool, layoutDirection: LayoutDirection) -> Bool {
        isRightArrow == (layoutDirection == .leftToRight)
    }
}

/// The dimensions a ``SegmentedPicker`` derives from the theme for one `ControlSize`.
///
/// The track's inset counts toward the control's height, so the picker is exactly
/// `ControlMetrics.height` tall and lines up with buttons and chips of the same size.
struct SegmentedPickerMetrics: Hashable, Sendable {
    /// Space between the track's edge and the segments, and between adjacent segments.
    let trackInset: CGFloat
    /// Space between a segment's label and its leading and trailing edges.
    let segmentHorizontalInset: CGFloat
    /// Space between a segment's label and its top and bottom edges.
    let segmentVerticalInset: CGFloat
    /// The height of a segment whose label needs no more room.
    let segmentMinHeight: CGFloat

    /// - Parameters:
    ///   - control: The theme's dimensions for the picker's control size.
    ///   - maximumTrackInset: The widest inset the track may have. Compact control sizes use less.
    nonisolated init(control: ControlMetrics, maximumTrackInset: CGFloat) {
        trackInset = max(0, min(maximumTrackInset, control.verticalInset))
        segmentHorizontalInset = control.horizontalInset
        segmentVerticalInset = max(0, control.verticalInset - trackInset)
        segmentMinHeight = max(0, control.height - 2 * trackInset)
    }
}
