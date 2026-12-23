import Foundation

/// A small marker shown after a segment's label in a ``SegmentedPicker``.
///
/// Attach one to a segment with `segmentBadge(_:)`. The badge is spoken as the segment's
/// accessibility value, in full even when the drawn form is shortened.
///
/// ```swift
/// SegmentedPicker(selection: $folder) {
///     Text("Inbox").tag(Folder.inbox).segmentBadge(.count(unreadCount))
///     Text("Drafts").tag(Folder.drafts).segmentBadge(hasDraft ? .dot : nil)
/// }
/// ```
public enum SegmentBadge: Sendable, Hashable {
    /// A plain dot. VoiceOver reads a localized "New".
    case dot
    /// A number. Values above 99 are drawn as "99+" and spoken in full. Zero and negative
    /// values show no badge, so a count can be passed without checking it first.
    case count(Int)
    /// A short piece of caller-supplied text, drawn and spoken verbatim. Empty text shows no badge.
    case text(String)
}

extension SegmentBadge {
    /// The form a badge takes on screen.
    enum Presentation: Hashable, Sendable {
        case dot
        case label(String)
    }

    /// The largest count drawn in full.
    static let countLimit = 99

    /// What to draw for this badge, or `nil` when it shows nothing.
    ///
    /// - Parameter locale: The locale whose digits format a count.
    nonisolated func presentation(locale: Locale) -> Presentation? {
        switch self {
        case .dot:
            return .dot
        case .count(let count):
            guard count > 0 else { return nil }
            guard count > Self.countLimit else { return .label(count.formatted(.number.locale(locale))) }
            return .label("\(Self.countLimit.formatted(.number.locale(locale)))+")
        case .text(let text):
            return text.isEmpty ? nil : .label(text)
        }
    }

    /// The full value to speak for a count or text badge. `nil` for a dot, which has a localized
    /// description instead, and for a badge that shows nothing.
    ///
    /// - Parameter locale: The locale whose digits format a count.
    nonisolated func spokenValue(locale: Locale) -> String? {
        switch self {
        case .dot:
            return nil
        case .count(let count):
            return count > 0 ? count.formatted(.number.locale(locale)) : nil
        case .text(let text):
            return text.isEmpty ? nil : text
        }
    }
}
