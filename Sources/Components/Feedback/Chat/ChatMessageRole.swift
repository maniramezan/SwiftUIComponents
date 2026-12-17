import SwiftUI

/// The conversational role attached to a chat message.
///
/// Used by `ChatBubble`, `ChatBubbleView`, and `TypingIndicatorBubbleView` to
/// pick a side-of-screen alignment and a theme-driven background tint.
public enum ChatMessageRole: String, Sendable, Hashable, Codable {

    /// A message sent by the human user. Aligns to the right edge with a
    /// prominent background.
    case user

    /// A message produced by an AI assistant or bot. Aligns to the left
    /// edge with a softer background and supports markdown rendering in the
    /// text-content convenience initializer.
    case assistant

    /// A system message such as a tool call result or an automated notice.
    /// Aligns to the left edge with a neutral background.
    case system

    /// Returns the stack alignment for the bubble and its accessories.
    ///
    /// - Parameter direction: The interface direction of the enclosing stack.
    /// - Returns: The alignment that places user messages on the right and other messages on the left.
    public func horizontalAlignment(in direction: LayoutDirection) -> HorizontalAlignment {
        switch self {
        case .user: direction == .leftToRight ? .trailing : .leading
        case .assistant, .system: direction == .leftToRight ? .leading : .trailing
        }
    }
}
