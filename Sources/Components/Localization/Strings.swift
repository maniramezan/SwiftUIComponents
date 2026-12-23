import Foundation

/// Typed access to localized strings stored in the package string catalog.
@usableFromInline
enum Strings {
    enum FloatingAction {
        static let expanded = LocalizedStringResource(
            "Expanded",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Accessibility value for an expandable selection row or floating action button showing its actions."
        )

        static let collapsed = LocalizedStringResource(
            "Collapsed",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility value for an expandable selection row or floating action button hiding its actions."
        )
    }

    enum Toolbar {
        static let close = LocalizedStringResource(
            "Close",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility label for the dismiss/close button in sheets and modal presentations."
        )
    }

    enum ErrorView {
        static let defaultTitle = LocalizedStringResource(
            "Error",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Default section header title for error sections."
        )

        static func accessibilityLabel(_ message: String) -> LocalizedStringResource {
            LocalizedStringResource(
                "Error: \(message)",
                bundle: .atURL(Bundle.module.bundleURL),
                comment:
                    "Accessibility label for an inline error banner. The interpolated value is the error message; the \"Error\" prefix conveys the error nature to VoiceOver users, who cannot perceive the red tint."
            )
        }
    }

    @usableFromInline
    enum Search {
        @usableFromInline
        static let placeholder = LocalizedStringResource(
            "Search",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Placeholder shown in an empty search field when the caller supplies no placeholder of its own."
        )

        static let clearButton = LocalizedStringResource(
            "Clear search",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility label for the button that clears the current text in a search field."
        )
    }

    enum SegmentedPicker {
        static let dotBadge = LocalizedStringResource(
            "New",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Accessibility value of a segment in a segmented control that shows a dot badge, meaning the segment has new content."
        )
    }

    enum Toast {
        /// Accessibility label for a toast, prefixed with its role so VoiceOver
        /// users perceive the semantic nature that the color tint conveys visually.
        static func accessibilityLabel(role: ToastRole, message: String) -> LocalizedStringResource {
            switch role {
            case .info:
                return LocalizedStringResource(
                    "Information: \(message)",
                    bundle: .atURL(Bundle.module.bundleURL),
                    comment:
                        "Accessibility label for an informational toast. The interpolated value is the message; the \"Information\" prefix conveys the role to VoiceOver users, who cannot perceive the tint."
                )
            case .success:
                return LocalizedStringResource(
                    "Success: \(message)",
                    bundle: .atURL(Bundle.module.bundleURL),
                    comment:
                        "Accessibility label for a success toast. The interpolated value is the message; the \"Success\" prefix conveys the role to VoiceOver users, who cannot perceive the tint."
                )
            case .warning:
                return LocalizedStringResource(
                    "Warning: \(message)",
                    bundle: .atURL(Bundle.module.bundleURL),
                    comment:
                        "Accessibility label for a warning toast. The interpolated value is the message; the \"Warning\" prefix conveys the role to VoiceOver users, who cannot perceive the tint."
                )
            case .error:
                return LocalizedStringResource(
                    "Error: \(message)",
                    bundle: .atURL(Bundle.module.bundleURL),
                    comment:
                        "Accessibility label for an error toast. The interpolated value is the message; the \"Error\" prefix conveys the role to VoiceOver users, who cannot perceive the tint."
                )
            }
        }
    }

    @usableFromInline
    enum ChatComposer {
        @usableFromInline
        static let placeholder = LocalizedStringResource(
            "Message",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Placeholder shown in an empty chat message field when the caller supplies no placeholder of its own."
        )

        static let fieldLabel = LocalizedStringResource(
            "Message",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Placeholder shown in an empty chat message field when the caller supplies no placeholder of its own."
        )

        static let sendButton = LocalizedStringResource(
            "Send",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility label for the button that sends the typed chat message."
        )

        static let startVoiceButton = LocalizedStringResource(
            "Start voice input",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility label for the microphone button that starts dictating a chat message."
        )

        static let stopVoiceButton = LocalizedStringResource(
            "Stop voice input",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility label for the button that stops dictating a chat message while listening."
        )

        static let processingVoice = LocalizedStringResource(
            "Processing speech",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Accessibility label for the progress indicator shown while dictated speech is turned into text."
        )
    }

    enum Chat {
        static let typingIndicator = LocalizedStringResource(
            "Typing",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Accessibility label for the animated three-dot indicator shown while a response is being composed."
        )

        /// Spoken name of the speaker for a chat bubble, so VoiceOver users can tell
        /// who said what without relying on bubble alignment or tint.
        static func speaker(_ role: ChatMessageRole) -> LocalizedStringResource {
            switch role {
            case .user:
                LocalizedStringResource(
                    "You",
                    bundle: .atURL(Bundle.module.bundleURL),
                    comment:
                        "Accessibility label naming the speaker of a chat bubble sent by the person using the app."
                )
            case .assistant:
                LocalizedStringResource(
                    "Assistant",
                    bundle: .atURL(Bundle.module.bundleURL),
                    comment:
                        "Accessibility label naming the speaker of a chat bubble written by an AI assistant or bot."
                )
            case .system:
                LocalizedStringResource(
                    "System",
                    bundle: .atURL(Bundle.module.bundleURL),
                    comment:
                        "Accessibility label naming the speaker of an automated system message in a chat conversation."
                )
            }
        }
    }

    enum Button {
        static let loading = LocalizedStringResource(
            "Loading",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Accessibility value announced on a button while it is in its loading state and temporarily disabled."
        )
    }

    enum MenuPicker {
        static let options = LocalizedStringResource(
            "Options",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility label of the menu picker's list of selectable values."
        )

        static func selectedOption(_ title: String) -> LocalizedStringResource {
            LocalizedStringResource(
                "Selected option: \(title)",
                bundle: .atURL(Bundle.module.bundleURL),
                comment:
                    "Accessibility label showing the currently selected value in the menu picker. The interpolated value is replaced with the selected option text."
            )
        }

        static let changeSelectionHint = LocalizedStringResource(
            "Opens a picker to change the selected value",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility hint describing that activating the menu picker opens a selection interface."
        )
    }

    enum FlipCard {
        static let flipAction = LocalizedStringResource(
            "Flip",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility custom action label for flipping a two-sided card to its other face."
        )

        static let flipHint = LocalizedStringResource(
            "Double tap to flip the card",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility hint describing that activating the card flips it to reveal the other face."
        )
    }

    enum Pagination {
        static let indicatorLabel = LocalizedStringResource(
            "Page indicator",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility label for the page-position indicator of a paged view."
        )

        static func pageOfTotal(_ index: Int, _ total: Int, _ title: String) -> LocalizedStringResource {
            LocalizedStringResource(
                "Page \(index) of \(total), \(title)",
                bundle: .atURL(Bundle.module.bundleURL),
                comment:
                    "Accessibility value announced for the page indicator. Interpolations are the 1-based page number, the total page count, and the title of the current page."
            )
        }

        static let nextPageAction = LocalizedStringResource(
            "Next page",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility action label for advancing the paged view to the next page."
        )

        static let previousPageAction = LocalizedStringResource(
            "Previous page",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Accessibility action label for moving the paged view to the previous page."
        )
    }

    enum Questionnaire {
        static let back = LocalizedStringResource(
            "Back",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Button title that returns a step-by-step questionnaire to the previous question."
        )

        static let next = LocalizedStringResource(
            "Next",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Button title that moves a step-by-step questionnaire to the next question."
        )

        static let done = LocalizedStringResource(
            "Done",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Button title on the last question of a step-by-step questionnaire that submits all answers."
        )

        static let skip = LocalizedStringResource(
            "Skip",
            bundle: .atURL(Bundle.module.bundleURL),
            comment:
                "Button title that skips the remaining questions of a step-by-step questionnaire without answering."
        )

        static let optional = LocalizedStringResource(
            "Optional",
            bundle: .atURL(Bundle.module.bundleURL),
            comment: "Caption under a questionnaire question that can be left unanswered."
        )

        static func progress(_ index: Int, _ total: Int) -> LocalizedStringResource {
            LocalizedStringResource(
                "Question \(index) of \(total)",
                bundle: .atURL(Bundle.module.bundleURL),
                comment:
                    "Progress label above a step-by-step questionnaire. Interpolations are the 1-based number of the current question and the total number of questions."
            )
        }
    }
}
