import SwiftUI

/// Marks the selection indicator among a ``SegmentedPickerLayout``'s subviews.
struct SegmentedPickerIndicatorKey: LayoutValueKey {
    static let defaultValue = false
}

/// Lays out a segmented picker's segments in a row and puts the indicator, when there is one,
/// exactly behind the selected segment.
///
/// The indicator is a subview of the layout rather than a background of the selected segment, so
/// it keeps one identity while the selection changes and SwiftUI animates it from one segment's
/// frame to the next.
struct SegmentedPickerLayout: Layout {
    var sizing: SegmentedPickerSizing
    var spacing: CGFloat
    var selectedIndex: Int?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let ideals = subviews.filter { !$0[SegmentedPickerIndicatorKey.self] }.map { $0.sizeThatFits(.unspecified) }
        let widths = SegmentedPickerMath.widths(
            idealWidths: ideals.map(\.width),
            availableWidth: proposal.width,
            spacing: spacing,
            sizing: sizing
        )
        return CGSize(
            width: SegmentedPickerMath.totalWidth(widths, spacing: spacing),
            height: ideals.map(\.height).max() ?? 0
        )
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        let segments = subviews.filter { !$0[SegmentedPickerIndicatorKey.self] }
        let widths = SegmentedPickerMath.widths(
            idealWidths: segments.map { $0.sizeThatFits(.unspecified).width },
            availableWidth: bounds.width,
            spacing: spacing,
            sizing: sizing
        )
        var x = bounds.minX
        var selectedFrame: CGRect?
        for (index, (segment, width)) in zip(segments, widths).enumerated() {
            let frame = CGRect(x: x, y: bounds.minY, width: width, height: bounds.height)
            segment.place(at: frame.origin, anchor: .topLeading, proposal: ProposedViewSize(frame.size))
            if index == selectedIndex {
                selectedFrame = frame
            }
            x += width + spacing
        }
        // An indicator that is fading out is no longer among the subviews, so at most one is here.
        guard let indicator = subviews.first(where: { $0[SegmentedPickerIndicatorKey.self] }), let selectedFrame
        else { return }
        indicator.place(
            at: selectedFrame.origin, anchor: .topLeading, proposal: ProposedViewSize(selectedFrame.size))
    }
}
