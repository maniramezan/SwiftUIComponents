import DesignSystem
import SwiftUI

/// Applies the standard geometry for a capsule "pill". See `designPillMetrics(horizontalPadding:)`.
struct PillMetrics: ViewModifier {
    let horizontalPadding: CGFloat?
    @Environment(\.designTheme) private var theme
    @Environment(\.controlSize) private var controlSize

    func body(content: Content) -> some View {
        let metrics = theme.controls.metrics(for: controlSize)
        content
            .padding(.horizontal, horizontalPadding ?? metrics.horizontalInset)
            .padding(.vertical, metrics.verticalInset)
            .frame(minHeight: metrics.height)
            .contentShape(
                MinimumHitRegion(shape: Capsule(style: .continuous), minimum: theme.controls.minimumHitTarget)
            )
    }
}

public extension View {
    /// Applies standard capsule-pill geometry: the insets and height that `theme.controls` gives
    /// the environment's `controlSize`, and a capsule touch area no smaller than
    /// `theme.controls.minimumHitTarget`.
    ///
    /// ```swift
    /// Text("Tag")
    ///     .designPillMetrics()
    ///     .designCapsuleSurface(isSelected: true)
    /// ```
    ///
    /// - Parameter horizontalPadding: Horizontal padding override. Defaults to the control
    ///   size's `horizontalInset`.
    func designPillMetrics(horizontalPadding: CGFloat? = nil) -> some View {
        modifier(PillMetrics(horizontalPadding: horizontalPadding))
    }
}
