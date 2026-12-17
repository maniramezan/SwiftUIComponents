import SwiftUI
import Testing

@testable import Components

/// Verifies role placement independently of message direction.
@MainActor
@Suite("ChatBubbleLayout")
struct ChatBubbleLayoutTests {

    // MARK: - Role alignment

    @Test(
        "user stays on the right and other roles stay on the left",
        arguments: [LayoutDirection.leftToRight, .rightToLeft])
    func fixedSides(direction: LayoutDirection) {
        let right: HorizontalAlignment = direction == .leftToRight ? .trailing : .leading
        let left: HorizontalAlignment = direction == .leftToRight ? .leading : .trailing
        #expect(ChatMessageRole.user.horizontalAlignment(in: direction) == right)
        #expect(ChatMessageRole.assistant.horizontalAlignment(in: direction) == left)
        #expect(ChatMessageRole.system.horizontalAlignment(in: direction) == left)
    }

    // MARK: - Content direction

    @Test("no override inherits the ambient layout direction")
    func inheritsAmbient() {
        #expect(ChatBubbleLayout.contentDirection(override: nil, ambient: .leftToRight) == .leftToRight)
        #expect(ChatBubbleLayout.contentDirection(override: nil, ambient: .rightToLeft) == .rightToLeft)
    }

    @Test("an override wins over the ambient layout direction")
    func overrideWins() {
        #expect(ChatBubbleLayout.contentDirection(override: .rightToLeft, ambient: .leftToRight) == .rightToLeft)
        #expect(ChatBubbleLayout.contentDirection(override: .leftToRight, ambient: .rightToLeft) == .leftToRight)
    }

    @Test("an override matching the ambient direction is a no-op")
    func redundantOverride() {
        #expect(ChatBubbleLayout.contentDirection(override: .leftToRight, ambient: .leftToRight) == .leftToRight)
        #expect(ChatBubbleLayout.contentDirection(override: .rightToLeft, ambient: .rightToLeft) == .rightToLeft)
    }

    // MARK: - Rendering

    @Test("right-to-left content renders inside a left-to-right hierarchy")
    func rightToLeftContentInLeftToRightInterface() {
        renderForCoverage(
            VStack {
                ChatBubbleView(role: .user, content: "مرحبا", contentLayoutDirection: .rightToLeft)
                ChatBubbleView(role: .assistant, content: "أهلا بك", contentLayoutDirection: .rightToLeft)
            }
            .environment(\.layoutDirection, .leftToRight)
        )
    }

    @Test("a right-to-left interface renders with inherited content direction")
    func mirroredInterface() {
        renderForCoverage(
            VStack {
                ChatBubbleView(role: .user, content: "مرحبا")
                ChatBubbleView(role: .assistant, content: "أهلا بك")
            }
            .environment(\.layoutDirection, .rightToLeft)
        )
    }

    @Test("structured bubbles forward the content direction override")
    func structuredForwardsOverride() {
        renderForCoverage(
            StructuredChatBubbleView(
                role: .assistant,
                content: """
                    ## Summary
                    First section body.

                    ## Details
                    Second section body.
                    """,
                contentLayoutDirection: .rightToLeft
            )
        )
    }

    @Test("the structured bubble's plain fallback forwards the content direction override")
    func structuredFallbackForwardsOverride() {
        renderForCoverage(
            StructuredChatBubbleView(
                role: .assistant,
                content: "A single unstructured reply.",
                contentLayoutDirection: .rightToLeft
            )
        )
    }

    @Test("ChatBubble accepts a content direction override for every role")
    func customContentOverrideForAllRoles() {
        for role in [ChatMessageRole.user, .assistant, .system] {
            renderForCoverage(
                ChatBubble(role: role, contentLayoutDirection: .rightToLeft) {
                    Text("Custom")
                }
            )
        }
    }
}
