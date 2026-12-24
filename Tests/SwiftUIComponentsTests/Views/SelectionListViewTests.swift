import DesignSystem
import SwiftUI
import TestCommonsUI
import Testing
@testable import Components

#if canImport(AppKit)
    import AppKit
#endif

// MARK: - Shared fixture

private func leaf(_ id: String, _ title: String, subtitle: String? = nil) -> SelectionNode<String> {
    SelectionNode(id: id, title: title, subtitle: subtitle)
}

private let sampleNodes: [SelectionNode<String>] = [
    leaf("water", "Water", subtitle: "still"),
    leaf("juice", "Juice"),
    SelectionNode(
        id: "fruit", title: "Fruit",
        children: [
            leaf("apple", "Apple", subtitle: "green"),
            leaf("banana", "Banana", subtitle: "yellow"),
            leaf("mango", "Mango", subtitle: "ripe"),
        ]),
]

// MARK: - filtered: passthrough

@Test("filtered returns all nodes for an empty query")
func filteredReturnsAllForEmptyQuery() {
    let result = filteredSelectionNodes(sampleNodes, query: "")
    #expect(result.map(\.id) == ["water", "juice", "fruit"])
}

@Test("filtered returns all nodes for a whitespace-only query")
func filteredReturnsAllForWhitespaceQuery() {
    let result = filteredSelectionNodes(sampleNodes, query: "   ")
    #expect(result.count == sampleNodes.count)
}

// MARK: - filtered: leaves

@Test("filtered matches a leaf by title")
func filteredMatchesLeafTitle() {
    let result = filteredSelectionNodes(sampleNodes, query: "Juice")
    #expect(result.map(\.id) == ["juice"])
}

@Test("filtered matches a leaf by subtitle and is case-insensitive")
func filteredMatchesLeafSubtitleCaseInsensitive() {
    let result = filteredSelectionNodes(sampleNodes, query: "STILL")
    #expect(result.map(\.id) == ["water"])
}

// MARK: - filtered: parents

@Test("filtered keeps all children when the parent title matches")
func filteredKeepsAllChildrenOnParentMatch() {
    let result = filteredSelectionNodes(sampleNodes, query: "Fruit")
    #expect(result.map(\.id) == ["fruit"])
    #expect(result.first?.children.map(\.id) == ["apple", "banana", "mango"])
}

@Test("filtered prunes a parent to only its matching children")
func filteredPrunesChildrenOnChildMatch() {
    let result = filteredSelectionNodes(sampleNodes, query: "Banana")
    #expect(result.map(\.id) == ["fruit"])
    #expect(result.first?.children.map(\.id) == ["banana"])
}

@Test("filtered trims surrounding whitespace from the query")
func filteredTrimsQuery() {
    let result = filteredSelectionNodes(sampleNodes, query: "  Mango  ")
    #expect(result.first?.children.map(\.id) == ["mango"])
}

@Test("filtered returns no nodes when nothing matches")
func filteredReturnsEmptyWhenNoMatch() {
    let result = filteredSelectionNodes(sampleNodes, query: "zzz")
    #expect(result.isEmpty)
}

@Test("filtered preserves the original ordering of matches")
func filteredPreservesOrder() {
    let nodes = [leaf("1", "Alpha test"), leaf("2", "Beta"), leaf("3", "Gamma test")]
    let result = filteredSelectionNodes(nodes, query: "test")
    #expect(result.map(\.id) == ["1", "3"])
}

// MARK: - Full depth

private let deepNodes: [SelectionNode<String>] = [
    SelectionNode(
        id: "food", title: "Food",
        children: [
            SelectionNode(
                id: "citrus", title: "Citrus",
                children: [leaf("lemon", "Lemon"), leaf("orange", "Orange")]),
            leaf("bread", "Bread"),
        ]),
    leaf("water", "Water"),
]

@Test("filtered searches every level and prunes to the matching branch")
func filteredSearchesEveryLevel() {
    let result = filteredSelectionNodes(deepNodes, query: "lemon")
    #expect(result.map(\.id) == ["food"])
    #expect(result.first?.children.map(\.id) == ["citrus"])
    #expect(result.first?.children.first?.children.map(\.id) == ["lemon"])
}

@Test("filtered keeps a matching nested parent whole")
func filteredKeepsNestedParent() {
    let result = filteredSelectionNodes(deepNodes, query: "citrus")
    #expect(result.first?.children.first?.children.map(\.id) == ["lemon", "orange"])
}

@Test("every ancestor of a selected node starts expanded")
func ancestorsOfSelectionExpand() {
    #expect(expandedSelectionIDs(revealing: ["orange"], in: deepNodes) == ["food", "citrus"])
    #expect(expandedSelectionIDs(revealing: ["bread"], in: deepNodes) == ["food"])
    #expect(expandedSelectionIDs(revealing: ["water"], in: deepNodes).isEmpty)
}

@Test("a parent summarizes the selected nodes at every depth, in display order")
func selectedDescendants() throws {
    let food = try #require(deepNodes.first)
    #expect(
        selectedDescendantTitles(of: food, selectedIDs: ["bread", "orange", "lemon"])
            == ["Lemon", "Orange", "Bread"])
}

#if canImport(AppKit)
    @Test("a third-level row is shown and selectable")
    @MainActor
    func deepRowsRender() {
        var identified: Set<String> = []
        renderForCoverage(
            SelectionListContentView(nodes: deepNodes, selectedID: "orange", onSelect: { _ in })
                .rowAccessibilityIdentifier {
                    identified.insert($0)
                    return "row.\($0)"
                },
            size: CGSize(width: 320, height: 600)
        )
        #expect(identified.isSuperset(of: ["food", "citrus", "lemon", "orange"]))
    }
#endif

// MARK: - SelectionNode

@Test("isLeaf reflects the presence of children")
func nodeIsLeaf() {
    #expect(leaf("a", "A").isLeaf)
    #expect(!SelectionNode(id: "p", title: "P", children: [leaf("c", "C")]).isLeaf)
}

@Test("SelectionNode defaults subtitle and glyph to nil")
func nodeDefaults() {
    let node = SelectionNode(id: 1, title: "Only title")
    #expect(node.subtitle == nil)
    #expect(node.leadingGlyph == nil)
    #expect(node.children.isEmpty)
}

@Test("replacingChildren keeps identity and metadata")
func replacingChildrenKeepsMetadata() {
    let parent = SelectionNode(
        id: "fruit", title: "Fruit", subtitle: "sub", leadingGlyph: "🍎", children: [leaf("apple", "Apple")])
    let replaced = parent.replacingChildren([leaf("banana", "Banana")])
    #expect(replaced.id == "fruit")
    #expect(replaced.title == "Fruit")
    #expect(replaced.subtitle == "sub")
    #expect(replaced.leadingGlyph == "🍎")
    #expect(replaced.children.map(\.id) == ["banana"])
}

// MARK: - init

@Test("single-choice init succeeds with a selected id")
@MainActor
func singleChoiceInitSucceeds() {
    _ = SelectionListView(
        title: "Category",
        nodes: sampleNodes,
        selectedID: "banana",
        isSearchable: true,
        onSelect: { _ in }
    )
}

@Test("multiple-choice init succeeds with a selection set")
@MainActor
func multipleChoiceInitSucceeds() {
    _ = SelectionListView(
        title: "Categories",
        nodes: sampleNodes,
        selectedIDs: ["apple", "water"],
        isSearchable: true,
        onToggle: { _ in }
    )
}

// MARK: - Rendering (leaf rows, expandable parent rows, child rows, empty state)

@Test("Leaf and parent rows render without searching")
@MainActor
func leafAndParentRowsRender() {
    renderForCoverage(
        SelectionListContentView(
            nodes: sampleNodes,
            selectedID: "banana",
            onSelect: { _ in }
        ),
        size: CGSize(width: 320, height: 500)
    )
}

@Test("showsContainerBackground false renders the plain list style")
@MainActor
func plainListStyleRenders() {
    renderForCoverage(
        SelectionListContentView(
            nodes: sampleNodes,
            selectedID: nil,
            showsContainerBackground: false,
            onSelect: { _ in }
        ),
        size: CGSize(width: 320, height: 500)
    )
}

@Test("row identifiers default to none and the builder resolves one for every row")
@MainActor
func rowIdentifiers() {
    let view = SelectionListContentView(
        nodes: sampleNodes,
        selectedID: "banana",
        onSelect: { _ in }
    )
    #expect(view.rowIdentifier("water") == nil)

    let identified = view.rowAccessibilityIdentifier { $0 == "juice" ? nil : "row.\($0)" }
    #expect(identified.rowIdentifier("water") == "row.water")
    #expect(identified.rowIdentifier("fruit") == "row.fruit")
    #expect(identified.rowIdentifier("banana") == "row.banana")
    #expect(identified.rowIdentifier("juice") == nil)
    renderForCoverage(identified, size: CGSize(width: 320, height: 500))
}

@Test("the sheet list passes row identifiers to its content")
@MainActor
func sheetRowIdentifiers() {
    let sheet = SelectionListView(
        title: "Drinks",
        nodes: sampleNodes,
        selectedIDs: ["apple"],
        onToggle: { _ in }
    )
    #expect(sheet.content.rowIdentifier("apple") == nil)

    let identified = sheet.rowAccessibilityIdentifier { "row.\($0)" }
    #expect(identified.content.rowIdentifier("apple") == "row.apple")
    renderForCoverage(identified, size: CGSize(width: 320, height: 500))
}

@Test("expanded chevron rotates toward the bottom in both layout directions")
func expandedChevronRotationFollowsLayoutDirection() {
    #expect(SelectionRowContent.expandedRotation(for: .leftToRight) == 90)
    #expect(SelectionRowContent.expandedRotation(for: .rightToLeft) == -90)
}

#if canImport(AppKit)
    @MainActor
    @Suite("Selection list interaction", .serialized)
    struct SelectionListInteractionTests {
        private func host(isSearchable: Bool = false) -> HostedView<SelectionListContentView<String>> {
            let hosted = HostedView(
                SelectionListContentView(
                    nodes: sampleNodes, selectedID: nil, isSearchable: isSearchable, onSelect: { _ in }),
                size: CGSize(width: 320, height: 500)
            )
            _ = hosted.waitForStableRender()
            return hosted
        }

        private func table(in view: NSView) throws -> NSTableView {
            func find(in view: NSView) -> NSTableView? {
                view as? NSTableView ?? view.subviews.lazy.compactMap { find(in: $0) }.first
            }
            return try #require(find(in: view))
        }

        @Test("Searching with no matches replaces the rows with the empty state")
        func emptySearch() throws {
            let hosted = host(isSearchable: true)
            defer { hosted.close() }
            let table = try table(in: hosted.hosting)
            #expect(table.numberOfRows == sampleNodes.count)

            let field = try #require(editableTextField(in: hosted.hosting))
            try replaceText("zzz", in: field, window: hosted.window)
            _ = hosted.waitForStableRender()

            #expect(table.numberOfRows == 0)
            let labels = accessibilitySnapshots(of: hosted).map(\.label)
            #expect(labels.contains { $0.contains("zzz") && $0.contains("No Results") })
        }

        @Test("Activating a parent row reveals its children, and activating it again hides them")
        func togglesExpansion() throws {
            let hosted = host()
            defer { hosted.close() }
            let table = try table(in: hosted.hosting)
            let parent = 2
            let collapsed = table.rect(ofRow: parent)
            let center = table.convert(CGPoint(x: collapsed.midX, y: collapsed.midY), to: nil)

            try click(at: center, in: hosted.window)
            _ = hosted.waitForStableRender()
            // Three children, each at least as tall as a hit target.
            #expect(table.rect(ofRow: parent).height >= collapsed.height + 3 * DefaultControls().minimumHitTarget)
            try click(at: center, in: hosted.window)
            _ = hosted.waitForStableRender()
            #expect(table.rect(ofRow: parent).height == collapsed.height)
        }
    }

    /// Text styles far enough apart that a view's size tells which one it used.
    private struct ProbeTypography: Typography {
        private let base = DefaultTypography()
        let bodySemibold = Font.system(size: 60)
        let subheadline = Font.system(size: 80)
        var largeTitle: Font { base.largeTitle }
        var title: Font { base.title }
        var title2: Font { base.title2 }
        var title3: Font { base.title3 }
        var headline: Font { base.headline }
        var body: Font { base.body }
        var callout: Font { base.callout }
        var footnote: Font { base.footnote }
        var caption: Font { base.caption }
        var caption2: Font { base.caption2 }
        var button: Font { base.button }
        var control: Font { base.control }
        var badge: Font { base.badge }
        var field: Font { base.field }
    }

    @MainActor
    @Suite("Selection row styling", .serialized)
    struct SelectionRowStylingTests {
        private func row(isSelected: Bool, subtitle: String? = nil) -> some View {
            SelectionRowContent(
                title: "Title", subtitle: subtitle, leadingGlyph: nil, isSelected: isSelected, depth: 0,
                disclosure: nil)
        }

        private func height(of view: some View) -> CGFloat {
            NSHostingController(rootView: view.designTheme(DefaultTheme(typography: ProbeTypography())))
                .sizeThatFits(in: CGSize(width: 400, height: 400)).height
        }

        @Test("A selected title is semibold and subtitles use the subheadline style")
        func fonts() {
            let plain = height(of: row(isSelected: false))
            #expect(height(of: row(isSelected: true)) > plain + 20)
            #expect(height(of: row(isSelected: false, subtitle: "Subtitle")) > plain + 60)
        }

        @Test("Only a selected title takes the primary color", arguments: [true, false])
        func titleColor(isSelected: Bool) throws {
            let hosted = HostedView(
                row(isSelected: isSelected)
                    .background(Color.black)
                    .designTheme(DefaultTheme(colors: ProbeColors())),
                size: CGSize(width: 300, height: 44), scale: 1
            )
            defer { hosted.close() }
            _ = hosted.waitForStableRender()
            let png = try #require(hosted.renderPNG())
            let bitmap = try #require(NSBitmapImageRep(data: png))
            // The checkmark is in the trailing half.
            let red = try bitmap.pixelCount(columns: 0..<150) { red, green, _ in red > 0.6 && green < 0.3 }
            #expect((red > 0) == isSelected)
        }
    }
#endif
