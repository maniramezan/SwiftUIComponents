import DesignSystem
import SwiftUI

/// A single row of ``SelectionListView``: a ``ListRow`` with an optional leading glyph and a
/// checkmark or disclosure chevron.
///
/// The row is always a button that reports taps through `action` — a leaf selects, a parent
/// toggles its disclosure.
struct SelectionRow: View {
    let title: String
    let subtitle: String?
    let leadingGlyph: String?
    let isSelected: Bool
    /// How many parents the row sits under; each one indents it a step.
    let depth: Int
    /// Disclosure state for an expandable parent row: `true` when expanded, `false`
    /// when collapsed, `nil` for leaf rows that show no chevron.
    let disclosure: Bool?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SelectionRowContent(
                title: title,
                subtitle: subtitle,
                leadingGlyph: leadingGlyph,
                isSelected: isSelected,
                depth: depth,
                disclosure: disclosure
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityValue(disclosureAccessibilityValue)
    }

    /// Announces the parent's disclosure state to VoiceOver; empty for leaf rows.
    private var disclosureAccessibilityValue: Text {
        switch disclosure {
        case true: Text(Strings.Disclosure.expanded)
        case false: Text(Strings.Disclosure.collapsed)
        case nil: Text(verbatim: "")
        }
    }
}

/// The glyph and ``ListRow`` of a ``SelectionRow``.
///
/// A dedicated `View` type — rather than an inline computed property — so
/// SwiftUI can diff and update it independently of the enclosing `Button`.
struct SelectionRowContent: View {
    let title: String
    let subtitle: String?
    let leadingGlyph: String?
    let isSelected: Bool
    let depth: Int
    let disclosure: Bool?

    @Environment(\.designTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.oneAndHalfUnits) {
            if let leadingGlyph {
                Text(leadingGlyph)
                    .font(theme.typography.title2)
                    .accessibilityHidden(true)
            }
            ListRow(
                title,
                subtitle: subtitle,
                textStyle: ListRowTextStyle(
                    titleFont: isSelected ? theme.typography.bodySemibold : nil,
                    titleColor: isSelected ? theme.colors.primary : nil,
                    subtitleFont: theme.typography.subheadline
                )
            ) {
                SelectionRowAccessory(isSelected: isSelected, disclosure: disclosure)
            }
        }
        .padding(.leading, theme.spacing.twoUnits * CGFloat(depth))
        .contentShape(Rectangle())
    }
}

/// The trailing checkmark of a selected row, or the chevron of an expandable one.
private struct SelectionRowAccessory: View {
    let isSelected: Bool
    let disclosure: Bool?

    @Environment(\.designTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        if isSelected {
            Image(systemName: "checkmark")
                .font(theme.typography.headline)
                .foregroundStyle(theme.colors.primary)
                .accessibilityHidden(true)
        } else if let disclosure {
            Image(systemName: "chevron.forward")
                .font(theme.typography.subheadlineSemibold)
                .rotationEffect(
                    .degrees(disclosure ? SelectionRowContent.expandedRotation(for: layoutDirection) : 0)
                )
                .accessibilityHidden(true)
        }
    }
}

extension SelectionRowContent {
    /// Degrees that turn the `chevron.forward` glyph to point down when expanded.
    ///
    /// The glyph mirrors to point left under a right-to-left layout while
    /// `rotationEffect` does not, so the rotation flips sign to still end up
    /// pointing down.
    nonisolated static func expandedRotation(for layoutDirection: LayoutDirection) -> Double {
        layoutDirection == .rightToLeft ? -90 : 90
    }
}
