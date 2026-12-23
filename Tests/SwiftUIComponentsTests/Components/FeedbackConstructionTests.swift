@testable import Components
import DesignSystem
import SwiftUI
import Testing

@Test("Feedback components are constructible")
@MainActor
func feedbackComponentsAreConstructible() {
    _ = LoadingView("Loading")
    _ = EmptyStateView(title: "No Items", message: "Try again", systemImage: "tray")
    _ = ErrorBanner("Something failed.")
    _ = ErrorSection(message: "Could not load.")
    _ = ErrorSection(title: "Network Error", message: "Offline.")
    _ = GhostLoadingBlock(height: 16)
    _ = GhostLoadingBlock(width: 120, height: 48, cornerRadius: 12)
    _ = ChatBubbleView(role: .user, content: "Hello")
    _ = ChatBubbleView(role: .assistant, content: "**Hi** there")
    _ = ChatBubbleView(role: .assistant, content: "", isTyping: true)
    _ = ChatBubble(role: .system) { Text("System") }
    _ = TypingDotsView()
    _ = TypingIndicatorBubbleView()
    _ = Text("Notice").designNoticeCard(background: .red)
    _ = Text("Notice Custom").designNoticeCard(background: .blue, cornerRadius: 10, padding: 12)
    _ = AsyncContentView(state: LoadingState<String, StubFailure>.idle) { value in
        Text(value)
    } loadingContent: {
        LoadingView()
    } errorContent: { failure in
        Text(failure.message)
    }
}

private struct StubFailure: Error, Equatable, Sendable {
    let message: String
}
