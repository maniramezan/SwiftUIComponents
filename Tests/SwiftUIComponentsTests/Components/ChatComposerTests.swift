import SwiftUI
import TestCommonsUI
import Testing

@testable import Components

@MainActor
@Suite("ChatComposer")
struct ChatComposerTests {

    @Test(
        "trailing action follows draft and voice state",
        arguments: [
            ("", nil, true, ChatComposerAction.send(isEnabled: false)),
            ("Hi", nil, true, .send(isEnabled: true)),
            ("Hi", nil, false, .send(isEnabled: false)),
            ("  \n", ChatComposerVoiceState.idle, true, .startVoice(isEnabled: true)),
            ("", .idle, false, .startVoice(isEnabled: false)),
            ("", .unavailable, true, .startVoice(isEnabled: false)),
            ("Hi", .idle, true, .send(isEnabled: true)),
            ("Hi", .listening(level: 0.4), false, .stopVoice(level: 0.4)),
            ("", .listening(level: 3), true, .stopVoice(level: 1)),
            ("Hi", .processing, true, .processing),
        ] as [(String, ChatComposerVoiceState?, Bool, ChatComposerAction)]
    )
    func resolvesAction(
        text: String, voiceState: ChatComposerVoiceState?, isEnabled: Bool,
        expected: ChatComposerAction
    ) {
        #expect(
            ChatComposerAction.resolve(text: text, voiceState: voiceState, isEnabled: isEnabled)
                == expected)
    }

    @Test("editing pauses only while the transcript is live")
    func editing() {
        #expect(ChatComposerAction.send(isEnabled: true).allowsEditing)
        #expect(ChatComposerAction.startVoice(isEnabled: false).allowsEditing)
        #expect(!ChatComposerAction.stopVoice(level: 0).allowsEditing)
        #expect(!ChatComposerAction.processing.allowsEditing)
    }

    @Test("stopping is always tappable; processing never is")
    func tappable() {
        #expect(ChatComposerAction.send(isEnabled: true).isTappable)
        #expect(!ChatComposerAction.send(isEnabled: false).isTappable)
        #expect(!ChatComposerAction.startVoice(isEnabled: false).isTappable)
        #expect(ChatComposerAction.stopVoice(level: 0).isTappable)
        #expect(!ChatComposerAction.processing.isTappable)
    }

    @Test("each action has its own VoiceOver label")
    func labels() {
        #expect(String(localized: ChatComposerAction.send(isEnabled: true).accessibilityLabel) == "Send")
        #expect(
            String(localized: ChatComposerAction.startVoice(isEnabled: true).accessibilityLabel)
                == "Start voice input")
        #expect(
            String(localized: ChatComposerAction.stopVoice(level: 0).accessibilityLabel)
                == "Stop voice input")
        #expect(String(localized: ChatComposerAction.processing.accessibilityLabel) == "Processing speech")
    }

    @Test("listening ring grows with level and clamps")
    func ringScale() {
        #expect(ChatComposerAction.ringScale(for: 0) == 0.8)
        #expect(ChatComposerAction.ringScale(for: -1) == 0.8)
        #expect(ChatComposerAction.ringScale(for: 1) == 0.8 + ChatComposerAction.ringMaximumGrowth)
        #expect(ChatComposerAction.ringScale(for: 5) == ChatComposerAction.ringScale(for: 1))
        #expect(ChatComposerAction.ringScale(for: 0.5) < ChatComposerAction.ringScale(for: 0.9))
    }

    @Test("renders with a custom placeholder that differs from the field name")
    func rendersCustomPrompt() {
        renderForCoverage(
            ChatComposer(text: .constant(""), prompt: "Ask anything") {},
            size: CGSize(width: 320, height: 120))
    }

    @Test(
        "renders every state",
        arguments: [
            nil, ChatComposerVoiceState.idle, .listening(level: 0.6), .processing, .unavailable,
        ] as [ChatComposerVoiceState?])
    func renders(voiceState: ChatComposerVoiceState?) {
        renderForCoverage(
            ChatComposer(
                text: .constant(voiceState == .idle ? "" : "Draft"),
                prompt: "Write something",
                voiceInput: voiceState.map {
                    ChatComposerVoiceInput(state: $0, onStart: {}, onStop: {})
                },
                onSend: {}
            ))
    }

    @Test("renders with the default prompt and disabled")
    func rendersDefaults() {
        renderForCoverage(ChatComposer(text: .constant(""), onSend: {}).disabled(true))
    }

    @Test("send is blocked separately from disabling, and can be re-allowed")
    func sendDisabledBuilder() {
        let composer = ChatComposer(text: .constant("Draft"), onSend: {})
        #expect(!composer.isSendDisabled)
        #expect(composer.sendDisabled().isSendDisabled)
        #expect(!composer.sendDisabled().sendDisabled(false).isSendDisabled)
        renderForCoverage(composer.sendDisabled())
    }

    @Test("voice input keeps its state and actions")
    func voiceInput() {
        var started = false
        var stopped = false
        let input = ChatComposerVoiceInput(
            state: .listening(level: 0.2), onStart: { started = true }, onStop: { stopped = true })
        input.onStart()
        input.onStop()
        #expect(input.state == .listening(level: 0.2))
        #expect(started && stopped)
    }
}

#if canImport(AppKit)
    @MainActor
    @Suite("ChatComposer disabled states", .serialized)
    struct ChatComposerDisabledTests {
        private static let size = CGSize(width: 320, height: 60)
        private static let trailingButton = CGPoint(x: 298, y: 30)

        private final class Calls {
            var sends = 0
            var stops = 0
        }

        private func composer(_ calls: Calls, voiceState: ChatComposerVoiceState?) -> ChatComposer {
            ChatComposer(
                text: .constant("Draft"),
                voiceInput: voiceState.map {
                    ChatComposerVoiceInput(state: $0, onStart: {}, onStop: { calls.stops += 1 })
                },
                onSend: { calls.sends += 1 }
            )
        }

        private func clickTrailingButton(_ view: some View) throws {
            let host = HostedView(view, size: Self.size)
            defer { host.close() }
            _ = host.waitForStableRender(minimumFrames: 3, requiredStableFrames: 2)
            try click(at: Self.trailingButton, in: host.window)
        }

        @Test("an active recording can be stopped inside a disabled composer")
        func stopsWhileDisabled() throws {
            let calls = Calls()
            try clickTrailingButton(composer(calls, voiceState: .listening(level: 0.5)).disabled(true))
            #expect(calls.stops == 1)
        }

        @Test("a disabled or send-disabled composer doesn't send")
        func blocksSending() throws {
            let calls = Calls()
            try clickTrailingButton(composer(calls, voiceState: nil))
            #expect(calls.sends == 1)
            try clickTrailingButton(composer(calls, voiceState: nil).disabled(true))
            try clickTrailingButton(composer(calls, voiceState: nil).sendDisabled())
            #expect(calls.sends == 1)
        }
    }
#endif
