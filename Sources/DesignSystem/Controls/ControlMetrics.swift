import SwiftUI

/// The visual dimensions of a control at one `ControlSize`.
///
/// Resolve a value with ``Controls/metrics(for:)``. Metrics describe what a control draws; the
/// area that responds to touch is ``Controls/minimumHitTarget``, so a small control can look
/// compact without becoming hard to tap.
public struct ControlMetrics: Hashable, Sendable {
    /// Minimum visual height, in points. Content that needs more room, such as text at an
    /// accessibility size, makes the control taller.
    public var height: CGFloat
    /// Space between the content and the leading and trailing edges, in points.
    public var horizontalInset: CGFloat
    /// Space between the content and the top and bottom edges, in points. Applies once content
    /// is too tall for ``height`` to leave any room around it.
    public var verticalInset: CGFloat

    /// Creates the dimensions for one control size.
    ///
    /// - Parameters:
    ///   - height: Minimum visual height, in points.
    ///   - horizontalInset: Leading and trailing content inset, in points.
    ///   - verticalInset: Top and bottom content inset, in points.
    public init(height: CGFloat, horizontalInset: CGFloat, verticalInset: CGFloat) {
        self.height = height
        self.horizontalInset = horizontalInset
        self.verticalInset = verticalInset
    }
}
