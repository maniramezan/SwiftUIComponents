import SwiftUI

/// Grows `shape` past the bounds it is given, as far as needed for each side to reach `minimum`.
///
/// Use it as a content shape so a control that draws smaller than the theme's
/// `controls.minimumHitTarget` still responds to touches over the full target. Mouse clicks on
/// macOS stay limited to the control's own bounds.
///
/// ```swift
/// label.contentShape(MinimumHitRegion(shape: Rectangle(), minimum: theme.controls.minimumHitTarget))
/// ```
struct MinimumHitRegion<Base: Shape>: Shape {
    let shape: Base
    let minimum: CGFloat

    nonisolated func path(in rect: CGRect) -> Path {
        shape.path(
            in: rect.insetBy(
                dx: min(0, (rect.width - minimum) / 2),
                dy: min(0, (rect.height - minimum) / 2)
            )
        )
    }
}
