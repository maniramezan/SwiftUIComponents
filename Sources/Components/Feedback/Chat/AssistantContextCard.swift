import DesignSystem
import SwiftUI

/// A context card shown at the top of an assistant conversation, describing
/// what the user is getting help with — for example the item, entry, or rule
/// the assistant has been asked about.
///
/// Callers resolve their own localized strings; this component owns no
/// copy of its own.
///
/// ```swift
/// AssistantContextCard(
///     title: "Example item",
///     highlight: "Label",
///     bodyText: "The sentence this item appeared in.",
///     bodyStyle: .quoted,
///     footnote: "From: Reference source"
/// )
/// ```
public struct AssistantContextCard: View {

    /// How the context card's body text should be styled.
    public enum BodyStyle: Sendable {
        /// Renders italic and wrapped in the environment locale's quotation marks — for
        /// quoting the passage the subject appeared in.
        case quoted
        /// Renders as a normal secondary line — for a plain description
        /// such as a structural pattern.
        case plain
    }

    private let title: String
    private let highlight: String?
    private let bodyText: String?
    private let bodyStyle: BodyStyle
    private let footnote: String?

    /// Creates an assistant context card.
    ///
    /// - Parameters:
    ///   - title: The primary subject, e.g. the item or rule name.
    ///   - highlight: An optional emphasized subtitle, e.g. a short label or
    ///     category. Hidden when `nil` or empty.
    ///   - bodyText: An optional supporting line, e.g. an example passage or
    ///     structural pattern. Hidden when `nil` or empty.
    ///   - bodyStyle: How `bodyText` is styled. Defaults to `.plain`.
    ///   - footnote: An optional trailing caption, e.g. a source
    ///     attribution. Hidden when `nil` or empty.
    public init(
        title: String,
        highlight: String? = nil,
        bodyText: String? = nil,
        bodyStyle: BodyStyle = .plain,
        footnote: String? = nil
    ) {
        self.title = title
        self.highlight = highlight
        self.bodyText = bodyText
        self.bodyStyle = bodyStyle
        self.footnote = footnote
    }

    @Environment(\.designTheme) private var theme

    public var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.oneUnit) {
            Text(title)
                .font(theme.typography.title3Semibold)
                .foregroundStyle(theme.colors.textPrimary)

            if let highlight, !highlight.isEmpty {
                Text(highlight)
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.colors.primary)
            }

            if let bodyText, !bodyText.isEmpty {
                AssistantContextCardBodyLine(text: bodyText, style: bodyStyle)
                    .font(theme.typography.subheadline)
                    .foregroundStyle(theme.colors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let footnote, !footnote.isEmpty {
                Text(footnote)
                    .font(theme.typography.caption)
                    .foregroundStyle(theme.colors.textTertiary)
            }
        }
        .designNoticeCard(
            background: theme.colors.containerSecondary,
            padding: theme.spacing.threeUnits
        )
    }

    nonisolated static func quoted(_ text: String, locale: Locale) -> String {
        "\(locale.quotationBeginDelimiter ?? "\"")\(text)\(locale.quotationEndDelimiter ?? "\"")"
    }
}

private struct AssistantContextCardBodyLine: View {
    let text: String
    let style: AssistantContextCard.BodyStyle
    @Environment(\.locale) private var locale

    var body: some View {
        switch style {
        case .quoted:
            Text(AssistantContextCard.quoted(text, locale: locale)).italic()
        case .plain:
            Text(text)
        }
    }
}

#Preview("Quoted context") {
    PreviewContent { theme in
        AssistantContextCard(
            title: "Example item",
            highlight: "Label",
            bodyText: "The sentence this item appeared in.",
            bodyStyle: .quoted,
            footnote: "From: Reference source"
        )
        .padding(theme.spacing.twoUnits)
    }
}

#Preview("Plain context") {
    PreviewContent { theme in
        AssistantContextCard(
            title: "Example pattern",
            highlight: "Category",
            bodyText: "PREFIX + BODY + SUFFIX",
            bodyStyle: .plain
        )
        .padding(theme.spacing.twoUnits)
    }
}
