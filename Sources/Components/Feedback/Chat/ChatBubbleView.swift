import DesignSystem
import SwiftUI

/// A text chat bubble that handles the common cases — role-tinted body,
/// optional typing indicator while empty, and markdown rendering for the
/// assistant role.
///
/// ```swift
/// ChatBubbleView(role: .assistant, content: "Hello! How can I help?")
/// ChatBubbleView(role: .user, content: "Why is the sky blue?")
/// ChatBubbleView(role: .assistant, content: "", isTyping: true)
/// ```
///
/// When `isTyping == true` and `content` is empty, the body is replaced with
/// an animated `TypingDotsView`. Otherwise, content is rendered as `Text`.
/// Assistant content is read as Markdown: bold, italics, links and inline code
/// are formatted, and paragraphs, lists and code blocks keep their line breaks.
///
/// For richer bodies — structured sections, inline embeds, tool-call cards —
/// use `ChatBubble` and supply your own content.
public struct ChatBubbleView: View {

    private let role: ChatMessageRole
    private let content: String
    private let isTyping: Bool
    private let contentLayoutDirection: LayoutDirection?

    /// Creates a text chat bubble.
    ///
    /// - Parameters:
    ///   - role: Conversational role; controls alignment and tint.
    ///   - content: The message text. Rendered as markdown when `role` is
    ///     `.assistant` and the text parses successfully.
    ///   - isTyping: When `true` and `content` is empty, an animated typing
    ///     indicator is shown instead of the text. Defaults to `false`.
    ///   - contentLayoutDirection: Lays the message text out in this
    ///     direction regardless of the surrounding interface — pass
    ///     `.rightToLeft` for a right-to-left reply inside a left-to-right
    ///     app. The bubble's side-of-screen alignment is unaffected. See
    ///     ``ChatBubble``. Defaults to `nil`, which inherits the ambient
    ///     layout direction.
    public init(
        role: ChatMessageRole,
        content: String,
        isTyping: Bool = false,
        contentLayoutDirection: LayoutDirection? = nil
    ) {
        self.role = role
        self.content = content
        self.isTyping = isTyping
        self.contentLayoutDirection = contentLayoutDirection
    }

    public var body: some View {
        ChatBubble(role: role, contentLayoutDirection: contentLayoutDirection) {
            ChatBubbleContent(role: role, content: content, isTyping: isTyping)
        }
    }
}

/// The text (or typing indicator) shown inside a ``ChatBubbleView``.
///
/// A dedicated `View` type — rather than an inline `@ViewBuilder` property —
/// so SwiftUI can diff and update this subtree independently of the rest of
/// `ChatBubbleView`.
private struct ChatBubbleContent: View {
    let role: ChatMessageRole
    let content: String
    let isTyping: Bool

    var body: some View {
        if isTyping, content.isEmpty {
            TypingDotsView()
        } else if role == .assistant {
            MarkdownText(source: content)
        } else {
            Text(content)
        }
    }
}

/// Markdown text that is parsed when its source changes, not each time it is drawn.
private struct MarkdownText: View {
    let source: String
    @State private var parsed: (source: String, text: AttributedString)?

    var body: some View {
        Group {
            if let parsed, parsed.source == source {
                Text(parsed.text)
            } else {
                Text(source)
            }
        }
        .onChange(of: source, initial: true) { _, source in
            parsed = (source, AttributedString(markdownOrPlainText: source))
        }
    }
}

#Preview("Chat bubbles — text") {
    PreviewContent { theme in
        VStack(spacing: theme.spacing.oneUnit) {
            ChatBubbleView(role: .user, content: "What does this option do?")
            ChatBubbleView(
                role: .assistant,
                content: "The *compact* option reduces the spacing between rows."
            )
            ChatBubbleView(role: .assistant, content: "", isTyping: true)
        }
        .padding(theme.spacing.twoUnits)
    }
}
