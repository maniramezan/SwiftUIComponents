@testable import Components
import SwiftUI
import Testing

extension ComponentSnapshotTests {

    // MARK: - Chat Composer

    @Test
    @MainActor func designChatComposer() {
        let view = VStack(spacing: 12) {
            ChatComposer(text: .constant("")) {}
            ChatComposer(
                text: .constant(""),
                voiceInput: ChatComposerVoiceInput(state: .idle, onStart: {}, onStop: {})
            ) {}
            ChatComposer(
                text: .constant("Dictated so far"),
                voiceInput: ChatComposerVoiceInput(
                    state: .listening(level: 0.7), onStart: {}, onStop: {})
            ) {}
        }
        .padding()
        .frame(width: 320)

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 220))
    }

    // MARK: - Empty State

    @Test
    @MainActor func designEmptyState() {
        let view = EmptyStateView(
            title: "No Components",
            message: "Create your first reusable component to get started.",
            systemImage: "shippingbox"
        ) {
            ThemeButton("Create Component") {}
        }
        .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 300))
    }

    // MARK: - Error Feedback

    @Test
    @MainActor func designErrorBanner() {
        let view = ErrorBanner("Something went wrong. Please try again.")
            .padding()
            .frame(width: 320)

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 80))
    }

    @Test
    @MainActor func designErrorSection() {
        let view = Form {
            ErrorSection(message: "Could not load data. Check your connection.")
        }
        .frame(width: 320)

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 120))
    }

    // MARK: - Loading

    @Test
    @MainActor func designLoading() {
        let view = LoadingView("Loading components…")
            .padding()

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 120))
    }
}
