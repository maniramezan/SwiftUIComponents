import SwiftUI

/// Which ends of a scroll view have content clipped beyond them.
///
/// `start` is the leading edge of a horizontal scroll view and the top of a vertical one.
struct ScrollEdgeOverflow: Hashable, Sendable {
    var start = false
    var end = false
}

/// Pure, `nonisolated` geometry and accessibility helpers shared by scrollable components, kept
/// outside the views so they can be tested without rendering.
enum ScrollLayoutMath {

    /// Determines which ends of a scroll view have content clipped beyond them.
    ///
    /// Content insets widen the scrollable range but hold no content, so an end counts only once
    /// content itself crosses the scroll view's edge. Content that fits never overflows, even
    /// while it rubber-bands.
    ///
    /// - Parameters:
    ///   - geometry: The scroll view's current geometry.
    ///   - axis: The scrolling axis to inspect.
    ///   - layoutDirection: The scroll view's layout direction.
    ///   - threshold: Distance, in points, ignored as sub-pixel noise.
    /// - Returns: The ends that have clipped content.
    nonisolated static func edgeOverflow(
        in geometry: ScrollGeometry,
        axis: Axis,
        layoutDirection: LayoutDirection,
        threshold: CGFloat = 1
    ) -> ScrollEdgeOverflow {
        let isHorizontal = axis == .horizontal
        let insets = geometry.contentInsets
        let insetLength = isHorizontal ? insets.leading + insets.trailing : insets.top + insets.bottom
        let contentLength = isHorizontal ? geometry.contentSize.width : geometry.contentSize.height
        // `containerSize` leaves the insets out; content is clipped only past the full viewport.
        let containerLength = isHorizontal ? geometry.containerSize.width : geometry.containerSize.height
        let viewportLength = containerLength + insetLength
        // SwiftUI measures a horizontal offset from the leading edge in both directions, but in
        // right-to-left layouts the reported value is too large by the total inset.
        var offset = isHorizontal ? geometry.contentOffset.x : geometry.contentOffset.y
        if isHorizontal, layoutDirection == .rightToLeft {
            offset -= insetLength
        }

        guard contentLength > containerLength + threshold else { return ScrollEdgeOverflow() }
        return ScrollEdgeOverflow(
            start: offset > threshold,
            end: offset + viewportLength < contentLength - threshold
        )
    }

    /// Converts an accessibility scroll edge into a logical index delta.
    /// Leading/trailing flip under right-to-left layout so VoiceOver always
    /// advances forward through the items.
    ///
    /// - Parameters:
    ///   - edge: The edge the user scrolled toward.
    ///   - layoutDirection: The active layout direction.
    /// - Returns: `-1` to move toward the start, `+1` toward the end.
    nonisolated static func accessibilityStep(
        for edge: Edge,
        layoutDirection: LayoutDirection
    ) -> Int {
        switch edge {
        case .leading:
            return layoutDirection == .rightToLeft ? +1 : -1
        case .trailing:
            return layoutDirection == .rightToLeft ? -1 : +1
        case .top:
            return -1
        case .bottom:
            return +1
        @unknown default:
            return +1
        }
    }
}
