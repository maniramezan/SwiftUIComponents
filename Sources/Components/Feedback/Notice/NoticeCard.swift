import DesignSystem
import SwiftUI

/// Applies the full-width, padded, rounded container used by inline notice, banner, and error
/// cards. See `designNoticeCard(background:cornerRadius:padding:)`.
struct NoticeCard: ViewModifier {
    let background: Color
    let cornerRadius: CGFloat?
    let padding: CGFloat?
    @Environment(\.designTheme) private var theme

    func body(content: Content) -> some View {
        let radius = cornerRadius ?? theme.radius.oneAndHalfUnits
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding ?? theme.spacing.twoUnits)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

public extension View {
    /// Applies a full-width, padded, rounded notice-card container using the
    /// given fill color.
    ///
    /// ```swift
    /// Text(message)
    ///     .designNoticeCard(background: theme.colors.error)
    /// ```
    ///
    /// - Parameters:
    ///   - background: The fill color of the card.
    ///   - cornerRadius: Corner radius override. Defaults to the theme's
    ///     `radius.oneAndHalfUnits`.
    ///   - padding: Padding override. Defaults to the theme's
    ///     `spacing.twoUnits`.
    func designNoticeCard(
        background: Color,
        cornerRadius: CGFloat? = nil,
        padding: CGFloat? = nil
    ) -> some View {
        modifier(NoticeCard(background: background, cornerRadius: cornerRadius, padding: padding))
    }
}
