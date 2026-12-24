import DesignSystem
import SwiftUI

/// Draws a ``SegmentBadge`` after a segment's label. Hidden from accessibility; the segment
/// speaks the badge as its value.
struct SegmentBadgeLabel: View {
    let badge: SegmentBadge?

    @Environment(\.designTheme) private var theme
    @Environment(\.locale) private var locale

    var body: some View {
        switch badge?.presentation(locale: locale) {
        case .dot:
            Circle()
                .fill(theme.colors.error)
                .frame(width: theme.spacing.oneUnit, height: theme.spacing.oneUnit)
                .accessibilityHidden(true)
        case .label(let text):
            Text(verbatim: text)
                .font(theme.typography.badge)
                .foregroundStyle(theme.colors.onError)
                .padding(.horizontal, theme.spacing.halfUnit)
                .padding(.vertical, theme.spacing.halfUnit / 2)
                .background(theme.colors.error, in: Capsule(style: .continuous))
                .fixedSize()
                .accessibilityHidden(true)
        case nil:
            EmptyView()
        }
    }
}

extension SegmentBadge {
    /// The accessibility value a segment speaks for this badge: the full count or text, or a
    /// localized "New" for a dot.
    ///
    /// - Parameter locale: The locale whose digits format a count.
    func accessibilityValue(locale: Locale) -> Text? {
        switch presentation(locale: locale) {
        case .dot:
            Text(Strings.SegmentedPicker.dotBadge)
        case .label(let text):
            Text(verbatim: spokenValue(locale: locale) ?? text)
        case nil:
            nil
        }
    }
}
