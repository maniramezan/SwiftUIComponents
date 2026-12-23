import Components
import DesignSystem
import SwiftUI

/// Live controls for ``ChatComposer``: prompt, disabled and send-disabled states, line limit, and
/// every voice state, plus a simulated dictation that streams a transcript into the draft.
struct ChatComposerDetailView: View {
    @State private var draft = ""
    @State private var prompt = "Message"
    @State private var isDisabled = false
    @State private var isSendDisabled = false
    @State private var maximumLines = 5
    @State private var showsVoiceInput = true
    @State private var voiceMode: VoiceMode = .idle
    @State private var level = 0.5
    @State private var sentMessages: [ChatComposerSentMessage] = []
    @State private var dictation: Dictation?
    @State private var dictationCount = 0
    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Composer") {
                ChatComposer(
                    text: $draft,
                    prompt: prompt,
                    lineLimit: 1...maximumLines,
                    voiceInput: showsVoiceInput
                        ? ChatComposerVoiceInput(
                            state: voiceMode.state(level: level),
                            onStart: startDictation,
                            onStop: stopDictation
                        ) : nil,
                    onSend: send
                )
                .sendDisabled(isSendDisabled)
                .disabled(isDisabled)
            }

            ShowcaseSection("Sent") {
                ChatComposerSentLog(messages: sentMessages)
            }

            ShowcaseSection("Controls") {
                VStack(alignment: .leading, spacing: theme.spacing.oneUnit) {
                    ShowcaseTextField("Prompt", text: $prompt)
                    Toggle("Disabled", isOn: $isDisabled)
                        .toggleStyle(ThemeToggleStyle())
                    Toggle("Send disabled", isOn: $isSendDisabled)
                        .toggleStyle(ThemeToggleStyle())
                    Stepper("Max lines: \(maximumLines)", value: $maximumLines, in: 1...8)
                    Toggle("Voice input", isOn: $showsVoiceInput)
                        .toggleStyle(ThemeToggleStyle())
                    if showsVoiceInput {
                        ShowcasePicker("Voice state", selection: $voiceMode) {
                            ForEach(VoiceMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        if voiceMode == .listening {
                            Slider(value: $level, in: 0...1) {
                                Text("Level")
                            }
                        }
                    }
                }
            }
        }
        .task(id: dictation) { await run(dictation) }
    }

    private func send() {
        sentMessages.append(ChatComposerSentMessage(text: draft))
        draft = ""
    }

    private func startDictation() {
        draft = ""
        voiceMode = .listening
        dictationCount += 1
        dictation = .streaming(dictationCount)
    }

    private func stopDictation() {
        voiceMode = .processing
        dictation = .finishing
    }

    /// Streams a canned transcript word by word with a random level, the way a recognizer would.
    /// The view's task cancels it when the step changes or the page goes away.
    private func run(_ step: Dictation?) async {
        switch step {
        case .streaming:
            for word in ["This", "message", "was", "dictated", "into", "the", "composer"] {
                try? await Task.sleep(for: .milliseconds(350))
                guard !Task.isCancelled else { return }
                level = Double.random(in: 0.3...1)
                draft = draft.isEmpty ? word : draft + " " + word
            }
            stopDictation()
        case .finishing:
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            voiceMode = .idle
            dictation = nil
        case nil:
            break
        }
    }
}

/// The step of the simulated dictation that is running.
private enum Dictation: Equatable {
    /// Words are arriving; the number tells one recording from the next.
    case streaming(Int)
    /// The recording stopped and the final transcript is being prepared.
    case finishing
}

/// One message sent from the showcase composer.
private struct ChatComposerSentMessage: Identifiable {
    let id = UUID()
    let text: String
}

/// The voice states selectable in the showcase controls.
private enum VoiceMode: String, CaseIterable, Identifiable {
    case idle = "Idle"
    case listening = "Listening"
    case processing = "Processing"
    case unavailable = "Unavailable"

    var id: String { rawValue }

    func state(level: Double) -> ChatComposerVoiceState {
        switch self {
        case .idle: .idle
        case .listening: .listening(level: level)
        case .processing: .processing
        case .unavailable: .unavailable
        }
    }
}

/// Messages sent from the showcase composer, newest last.
private struct ChatComposerSentLog: View {
    let messages: [ChatComposerSentMessage]
    @Environment(\.designTheme) private var theme

    var body: some View {
        if messages.isEmpty {
            Text("Nothing sent yet")
                .font(theme.typography.footnote)
                .foregroundStyle(theme.colors.textSecondary)
        } else {
            VStack(alignment: .trailing, spacing: theme.spacing.oneUnit) {
                ForEach(messages) { message in
                    ChatBubbleView(role: .user, content: message.text)
                }
            }
        }
    }
}

#Preview {
    ScrollView {
        ChatComposerDetailView()
            .padding()
    }
}
