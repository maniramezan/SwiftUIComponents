import DesignSystem
import SwiftUI
import Testing
@testable import Components

private struct Choice {
    let code: Int
    let name: String
}

private let shortChoices = [Choice(code: 1, name: "One"), Choice(code: 2, name: "Two")]
private let mixedChoices = shortChoices + [Choice(code: 3, name: "A considerably longer option")]

/// Renders a picker and returns the last width it reported.
@MainActor
private func renderedWidth(
    _ choices: [Choice],
    selection: Int = 1,
    fontFamily: String? = nil,
    style: MenuPicker<Int>.PresentationStyle = .menu
) -> CGFloat {
    var widths: [CGFloat] = []
    renderForCoverage(
        MenuPicker(
            items: choices, id: \.code, selection: .constant(selection), title: \.name, preferredStyle: style,
            onWidthChange: { widths.append($0) }
        )
        .designTheme(DefaultTheme(typography: DefaultTypography(fontFamily: fontFamily))),
        size: CGSize(width: 600, height: 200)
    )
    RunLoop.current.run(until: Date().addingTimeInterval(0.05))
    return widths.last ?? 0
}

@Suite("Menu picker options")
struct MenuPickerOptionTests {
    @Test("Items whose titles repeat all stay, in order")
    func keepsRepeatedTitles() {
        let choices = [Choice(code: 1, name: "Twin"), Choice(code: 2, name: "Twin"), Choice(code: 3, name: "Other")]

        let options = MenuPickerOption.unique(choices, id: \.code, title: \.name)

        #expect(options.map(\.id) == [1, 2, 3])
        #expect(options.map(\.title) == ["Twin", "Twin", "Other"])
    }

    @Test("An item that repeats an earlier ID is left out")
    func dropsRepeatedIDs() {
        let choices = [Choice(code: 1, name: "First"), Choice(code: 1, name: "Second")]

        let options = MenuPickerOption.unique(choices, id: \.code, title: \.name)

        #expect(options.map(\.title) == ["First"])
    }

    @Test(
        "Caller mistakes are identified",
        arguments: [
            (codes: [Int](), selection: 1, expected: [MenuPicker<Int>.InputProblem.noItems]),
            (codes: [1, 2], selection: 1, expected: []),
            (codes: [1, 2], selection: 9, expected: [.selectionNotInItems]),
            (codes: [1, 1], selection: 1, expected: [.duplicateIDs]),
            (codes: [1, 1], selection: 9, expected: [.duplicateIDs, .selectionNotInItems]),
        ])
    func identifiesInputProblems(codes: [Int], selection: Int, expected: [MenuPicker<Int>.InputProblem]) {
        let options = MenuPickerOption.unique(codes, id: \.self, title: \.description)

        #expect(
            MenuPicker.inputProblems(options: options, itemCount: codes.count, selection: selection) == expected)
    }

    @Test("Presentation follows the preferred style and item count", arguments: [0, 1, 3, 30, 31, 200])
    func choosesPresentation(count: Int) {
        #expect(MenuPicker<Int>.usesWheelSheet(for: .wheel, itemCount: count))
        #expect(!MenuPicker<Int>.usesWheelSheet(for: .menu, itemCount: count))
        #expect(MenuPicker<Int>.usesWheelSheet(for: .automatic, itemCount: count) == (count > 30))
    }
}

@Suite("Menu picker layout")
@MainActor
struct MenuPickerLayoutTests {
    @Test("The trigger keeps the widest option's width whichever option is selected")
    func widthFollowsWidestTitle() {
        let withShortSelection = renderedWidth(mixedChoices, selection: 1)
        let withLongSelection = renderedWidth(mixedChoices, selection: 3)

        #expect(withShortSelection == withLongSelection)
        #expect(withShortSelection > renderedWidth(shortChoices))
    }

    @Test("Short titles still reserve the minimum hit target")
    func reservesMinimumHitTarget() {
        let width = renderedWidth([Choice(code: 1, name: "I")])

        #expect(width >= DefaultControls().minimumHitTarget)
    }

    @Test("A theme's font family changes the measured width")
    func widthFollowsThemeFont() {
        #expect(renderedWidth(mixedChoices, fontFamily: "Menlo") != renderedWidth(mixedChoices))
    }

    @Test("A selection that no item has still leaves a full-width trigger")
    func missingSelectionKeepsWidth() {
        #expect(renderedWidth(mixedChoices, selection: 99) == renderedWidth(mixedChoices))
    }

    @Test("Both presentations of a long list report the same width")
    func presentationsShareSizing() {
        let choices = (1...31).map { Choice(code: $0, name: "Option \($0)") }
        let menu = renderedWidth(choices, style: .menu)

        #expect(menu > 0)
        #expect(renderedWidth(choices, style: .wheel) == menu)
    }

    @Test("An empty picker renders without trapping")
    func rendersWithoutItems() {
        #expect(renderedWidth([]) >= DefaultControls().minimumHitTarget)
    }
}
