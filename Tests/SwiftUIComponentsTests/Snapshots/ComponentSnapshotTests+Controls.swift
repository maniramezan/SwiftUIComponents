@testable import Components
import SwiftUI
import Testing

extension ComponentSnapshotTests {

    // MARK: - Search Bar

    @Test
    @MainActor func designSearchBar() {
        let view = SearchBar(text: .constant(""), placeholder: "Search components")
            .padding()
            .frame(width: 320)

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 80))
    }

    // MARK: - Toggle

    @Test
    @MainActor func designToggle() {
        let view = VStack(spacing: 12) {
            Toggle("Enabled", isOn: .constant(true))
                .toggleStyle(ThemeToggleStyle())
            Toggle("Disabled", isOn: .constant(false))
                .toggleStyle(ThemeToggleStyle())
        }
        .padding()
        .frame(width: 320)

        assertComponentSnapshot(view, size: CGSize(width: 320, height: 120))
    }

    // MARK: - Questionnaire

    @Test
    @MainActor func designQuestionnaireChoice() {
        let view = QuestionnaireView(
            questions: [
                QuestionnaireQuestion(
                    id: "option",
                    prompt: "Which option do you prefer?",
                    detail: "Choose one option.",
                    isRequired: true,
                    kind: .singleChoice(options: [
                        QuestionnaireOption("Option A"), QuestionnaireOption("Option B"),
                        QuestionnaireOption("Option C"),
                    ])
                ),
                QuestionnaireQuestion(id: "notes", prompt: "Anything else?", kind: .text(placeholder: "Notes")),
            ],
            answers: .constant(["option": .choices(["Option B"])]),
            onSubmit: { _ in },
            onSkip: {}
        )
        .frame(width: 390)

        assertComponentSnapshot(view, size: CGSize(width: 390, height: 420))
    }

    @Test
    @MainActor func designQuestionnaireNumber() {
        let view = QuestionnaireView(
            questions: [
                QuestionnaireQuestion(
                    id: "count",
                    prompt: "How many items?",
                    kind: .number(unitLabel: nil, range: 0...100, step: 1)
                )
            ],
            answers: .constant(["count": .number(20)]),
            onSubmit: { _ in }
        )
        .frame(width: 390)

        assertComponentSnapshot(view, size: CGSize(width: 390, height: 320))
    }
}
