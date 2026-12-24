import Foundation
import Testing

@testable import Components

@Suite("Markdown block layout")
struct MarkdownLayoutTests {
    @Test(
        "Block structure survives as line breaks and list markers",
        arguments: [
            ("First.\n\nSecond.", "First.\n\nSecond."),
            ("Intro:\n- one\n- two", "Intro:\n\n• one\n• two"),
            ("3. three\n4. four", "3. three\n4. four"),
            ("- outer\n  1. inner\n- last", "• outer\n    1. inner\n• last"),
            ("- one\n\n  more\n\n- two", "• one\n  more\n• two"),
            ("## Title\nBody", "Title\n\nBody"),
            ("```swift\nlet a = 1\n\nlet b = 2\n```\nAfter", "let a = 1\n\nlet b = 2\n\nAfter"),
            ("> one\n>\n> two", "one\n\ntwo"),
            ("| a | b |\n|---|---|\n| c | d |", "a | b\nc | d"),
            ("Just a line.", "Just a line."),
        ])
    func blockLayout(source: String, expected: String) {
        #expect(String(AttributedString(markdownOrPlainText: source).characters) == expected)
    }

    @Test("Inline formatting survives, headings are bold and code blocks are monospaced")
    func formatting() throws {
        let text = AttributedString(markdownOrPlainText: "# Head\n\nSome **bold** text\n\n```\ncode\n```")

        let heading = try #require(text.range(of: "Head"))
        #expect(text[heading].inlinePresentationIntent?.contains(.stronglyEmphasized) == true)
        let bold = try #require(text.range(of: "bold"))
        #expect(text[bold].inlinePresentationIntent?.contains(.stronglyEmphasized) == true)
        let code = try #require(text.range(of: "code"))
        #expect(text[code].inlinePresentationIntent?.contains(.code) == true)
    }
}
