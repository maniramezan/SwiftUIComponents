import Foundation

extension AttributedString {
    /// Initializes an `AttributedString` by parsing `string` as Markdown with
    /// full syntax interpretation, falling back to plain text when the source
    /// is not parseable as Markdown.
    ///
    /// `Text` ignores the block structure a full Markdown parse records, which would run
    /// paragraphs and list items together. Blocks are therefore written back out as line breaks
    /// and list markers, headings are emphasized and code blocks are monospaced.
    ///
    /// Use for user- or model-provided strings that *may* contain Markdown but
    /// must never crash on malformed input.
    ///
    /// - Parameter string: The source text to render.
    init(markdownOrPlainText string: String) {
        if let parsed = try? AttributedString(
            markdown: string,
            options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .full)
        ) {
            self = MarkdownBlockLayout.layOut(parsed)
        } else {
            self.init(string)
        }
    }
}

/// Turns the block intents of a parsed Markdown string into characters `Text` can draw.
private enum MarkdownBlockLayout {
    static func layOut(_ parsed: AttributedString) -> AttributedString {
        var result = AttributedString()
        var previous: PresentationIntent?
        var markedItems: Set<Int> = []
        for (intent, range) in parsed.runs[\.presentationIntent] {
            var block = AttributedString(parsed[range])
            if !result.characters.isEmpty {
                result += AttributedString(separator(after: previous, before: intent))
            }
            if let intent {
                style(&block, as: intent)
                result += AttributedString(marker(for: intent, marked: &markedItems))
            }
            result += block
            previous = intent
        }
        return result
    }

    /// One line break inside a list or table, a blank line between anything else.
    private static func separator(after previous: PresentationIntent?, before next: PresentationIntent?) -> String {
        guard let previous, let next else { return "\n\n" }
        let identities = Set(previous.components.map(\.identity))
        let shared = next.components.filter { identities.contains($0.identity) }.map(\.kind)
        if shared.contains(where: isList) { return "\n" }
        guard shared.contains(where: isTable) else { return "\n\n" }
        return shared.contains(where: isRow) ? " | " : "\n"
    }

    /// The indented bullet or number that opens a list item, or matching indentation for the
    /// item's later blocks.
    private static func marker(for intent: PresentationIntent, marked: inout Set<Int>) -> String {
        let components = intent.components
        guard let index = components.firstIndex(where: { listItemOrdinal($0.kind) != nil }),
            let ordinal = listItemOrdinal(components[index].kind)
        else { return "" }
        let depth = components.filter { isList($0.kind) }.count
        let indent = String(repeating: "    ", count: max(0, depth - 1))
        guard marked.insert(components[index].identity).inserted else { return indent + "  " }
        let isOrdered = components.dropFirst(index + 1).first?.kind == .orderedList
        return indent + (isOrdered ? "\(ordinal). " : "• ")
    }

    private static func style(_ block: inout AttributedString, as intent: PresentationIntent) {
        for component in intent.components {
            switch component.kind {
            case .header:
                add(.stronglyEmphasized, to: &block)
            case .codeBlock:
                if block.characters.last == "\n" { block.characters.removeLast() }
                add(.code, to: &block)
            default:
                break
            }
        }
    }

    private static func add(_ presentation: InlinePresentationIntent, to block: inout AttributedString) {
        for run in block.runs {
            block[run.range].inlinePresentationIntent = (run.inlinePresentationIntent ?? []).union(presentation)
        }
    }

    private static func listItemOrdinal(_ kind: PresentationIntent.Kind) -> Int? {
        if case .listItem(let ordinal) = kind { ordinal } else { nil }
    }

    private static func isList(_ kind: PresentationIntent.Kind) -> Bool {
        kind == .orderedList || kind == .unorderedList
    }

    private static func isTable(_ kind: PresentationIntent.Kind) -> Bool {
        if case .table = kind { true } else { false }
    }

    private static func isRow(_ kind: PresentationIntent.Kind) -> Bool {
        if case .tableRow = kind { return true }
        return kind == .tableHeaderRow
    }
}
