import CoreGraphics

/// Pure, `nonisolated` geometry helpers for ``CarouselRow``.
///
/// Extracting this math keeps the layout logic unit-testable without rendering
/// any SwiftUI view.
enum CarouselRowMath {

    /// The width each item should occupy for a given sizing strategy, or `nil`
    /// when the item should use its intrinsic width (or fall back to a
    /// container-relative frame because the viewport has not been measured yet).
    ///
    /// - Parameters:
    ///   - viewportWidth: The measured visible width of the scroll view. `0`
    ///     before the first layout pass.
    ///   - sizing: The requested sizing strategy.
    ///   - spacing: The inter-item spacing (also the leading/trailing content
    ///     margin), in points.
    /// - Returns: A concrete width in points, or `nil` to let the item size
    ///   itself / use a container-relative fallback.
    nonisolated static func itemWidth(
        viewportWidth: CGFloat,
        sizing: CarouselItemSizing,
        spacing: CGFloat
    ) -> CGFloat? {
        switch sizing.kind {
        case let .peek(visibleCount, peek):
            // Not yet measured — caller falls back to a container-relative frame
            // so items never collapse to zero width on the first frame.
            guard viewportWidth > 0 else { return nil }
            let count = max(1, visibleCount)
            // Reserve the peek sliver plus one spacing gap per visible item.
            let available = viewportWidth - peek - spacing * CGFloat(count)
            return max(0, available / CGFloat(count))
        case let .fixedWidth(width):
            return max(0, width)
        case .fitContent:
            return nil
        }
    }

    /// The number of items an accessibility scroll action advances by — one page
    /// of visible items for a peeking row, otherwise a single item.
    ///
    /// - Parameter sizing: The active sizing strategy.
    /// - Returns: The per-action index stride, at least `1`.
    nonisolated static func pageStride(sizing: CarouselItemSizing) -> Int {
        switch sizing.kind {
        case let .peek(visibleCount, _):
            return max(1, visibleCount)
        case .fixedWidth, .fitContent:
            return 1
        }
    }

    /// The item that starts the column an accessibility scroll action lands on. Items fill each
    /// column top to bottom, so a grid moves by whole columns.
    ///
    /// - Parameters:
    ///   - current: The position of the item currently at the leading edge.
    ///   - count: The number of items.
    ///   - rows: The number of stacked rows.
    ///   - columns: How many columns one action advances by.
    ///   - direction: `1` toward the end, `-1` toward the start.
    /// - Returns: A valid item position, or `0` for an empty collection.
    nonisolated static func accessibilityTarget(current: Int, count: Int, rows: Int, columns: Int, direction: Int)
        -> Int
    {
        guard count > 0 else { return 0 }
        let rowCount = max(1, rows)
        let lastColumn = (count - 1) / rowCount
        let column = min(max(0, current / rowCount + direction * max(1, columns)), lastColumn)
        return column * rowCount
    }
}
