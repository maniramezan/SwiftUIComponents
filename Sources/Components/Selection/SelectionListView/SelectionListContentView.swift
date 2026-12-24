import DesignSystem
import SwiftUI

/// The embeddable body of ``SelectionListView`` — an inline searchable selection list
/// with nested disclosure, without any surrounding `NavigationStack`, navigation
/// title, or dismiss control.
///
/// Use this directly when you want the selection list inside your own screen (for
/// example a full-screen onboarding step that already has its own header and primary
/// button). Use ``SelectionListView`` instead when presenting in a `.sheet`.
///
/// Rows come from a ``SelectionNode`` tree: leaf nodes are selectable, while parent
/// nodes expand inline to reveal their children, to any depth. The view is **controlled** — it reflects
/// the selection you pass in and reports taps through a callback; it never mutates the
/// selection. Selected rows show a checkmark, and a parent lists the selected rows below it
/// as its subtitle. Give rows UI automation identifiers with
/// ``rowAccessibilityIdentifier(_:)``.
///
/// ```swift
/// VStack {
///     header
///     SelectionListContentView(
///         nodes: nodes,
///         selectedID: choice,
///         isSearchable: true,
///         onSelect: { choice = $0 }
///     )
///     continueButton
/// }
/// ```
public struct SelectionListContentView<ID: Hashable>: View {

    // MARK: - Configuration

    private let nodes: [SelectionNode<ID>]
    private let selectedIDs: Set<ID>
    private let isSearchable: Bool
    private let searchPlaceholder: String?
    private let showsContainerBackground: Bool
    private let onSelect: (ID) -> Void
    private(set) var rowIdentifier: (ID) -> String? = { _ in nil }

    // MARK: - State

    @State private var query: String = ""
    @State private var expandedIDs: Set<ID> = []
    @State private var didPrepareExpansion = false
    @Environment(\.designTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a single-choice selection list.
    /// - Parameters:
    ///   - nodes: The root nodes to display. Leaves select directly; parents expand inline.
    ///   - selectedID: Identifier of the currently selected leaf or child, marked with a checkmark. Pass `nil` for no selection.
    ///   - isSearchable: When `true`, shows an inline search field that filters every level. Defaults to `false`.
    ///   - searchPlaceholder: Hint shown in the search field when it is empty. When `nil` (the default), a localized "Search" is shown.
    ///   - showsContainerBackground: When `false`, hides the grouped list background and uses a plain full-width style. Use this when embedding the list inside a screen that provides its own background (e.g. an onboarding step). Defaults to `true`.
    ///   - onSelect: Closure invoked with the chosen leaf or child identifier.
    public init(
        nodes: some RandomAccessCollection<SelectionNode<ID>>,
        selectedID: ID? = nil,
        isSearchable: Bool = false,
        searchPlaceholder: String? = nil,
        showsContainerBackground: Bool = true,
        onSelect: @escaping (ID) -> Void
    ) {
        self.nodes = Array(nodes)
        self.selectedIDs = selectedID.map { [$0] } ?? []
        self.isSearchable = isSearchable
        self.searchPlaceholder = searchPlaceholder
        self.showsContainerBackground = showsContainerBackground
        self.onSelect = onSelect
    }

    /// Creates a multiple-choice selection list.
    /// - Parameters:
    ///   - nodes: The root nodes to display. Leaves select directly; parents expand inline.
    ///   - selectedIDs: Identifiers of the currently selected leaves or children, each marked with a checkmark.
    ///   - isSearchable: When `true`, shows an inline search field that filters every level. Defaults to `false`.
    ///   - searchPlaceholder: Hint shown in the search field when it is empty. When `nil` (the default), a localized "Search" is shown.
    ///   - showsContainerBackground: When `false`, hides the grouped list background and uses a plain full-width style. Defaults to `true`.
    ///   - onToggle: Closure invoked with the tapped leaf or child identifier. Toggle its membership in your selection.
    public init(
        nodes: some RandomAccessCollection<SelectionNode<ID>>,
        selectedIDs: Set<ID>,
        isSearchable: Bool = false,
        searchPlaceholder: String? = nil,
        showsContainerBackground: Bool = true,
        onToggle: @escaping (ID) -> Void
    ) {
        self.nodes = Array(nodes)
        self.selectedIDs = selectedIDs
        self.isSearchable = isSearchable
        self.searchPlaceholder = searchPlaceholder
        self.showsContainerBackground = showsContainerBackground
        self.onSelect = onToggle
    }

    /// The SwiftUI body for the inline selection list.
    public var body: some View {
        VStack(spacing: theme.spacing.oneUnit) {
            if isSearchable {
                SearchBar(
                    text: $query,
                    placeholder: searchPlaceholder ?? String(localized: Strings.Search.placeholder)
                )
                .padding(.horizontal, theme.spacing.twoUnits)
            }
            // Each expandable parent is a single `ExpandableNodeRow` cell that owns its
            // children and animates its own height from a 0…1 progress. Driving the cell
            // height through `Animatable` lets the `List` interpolate it every frame, so the
            // rows below slide up in lockstep with the children clipping and fading away —
            // unlike a `DisclosureGroup` (or flat rows removed by `List` diffing), which
            // drop the children instantly and then close the gap, reading as a jump.
            SelectionListRows(
                nodes: visibleNodes,
                context: SelectionListContext(
                    selectedIDs: selectedIDs,
                    expandedIDs: expandedIDs,
                    isSearching: isSearching,
                    rowIdentifier: rowIdentifier,
                    onSelect: onSelect,
                    onToggleExpansion: toggleExpansion
                )
            )
            .modifier(SelectionListStyle(grouped: showsContainerBackground))
            .overlay {
                SelectionListEmptyState(shouldShow: visibleNodes.isEmpty && isSearching, query: query)
            }
        }
        .onAppear(perform: prepareExpansionIfNeeded)
    }

    // MARK: - Derived state

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isSearching: Bool {
        isSearchable && !trimmedQuery.isEmpty
    }

    private var visibleNodes: [SelectionNode<ID>] {
        filteredSelectionNodes(nodes, query: isSearchable ? query : "")
    }

    /// Toggles a parent's expansion, animating its ``ExpandableNodeRow`` height so the
    /// children and the rows below them slide smoothly. Ignored while searching, where
    /// every parent is force-expanded.
    ///
    /// Not `private` so tests can drive it directly rather than simulating a
    /// real tap on the row's disclosure button.
    func toggleExpansion(_ id: ID) {
        guard !isSearching else { return }
        withAnimation(theme.motion.animation(reducingMotion: reduceMotion)) {
            if expandedIDs.contains(id) {
                expandedIDs.remove(id)
            } else {
                expandedIDs.insert(id)
            }
        }
    }

    /// Expands every ancestor of a selected node once, so selections are visible on first appearance.
    private func prepareExpansionIfNeeded() {
        guard !didPrepareExpansion else { return }
        didPrepareExpansion = true
        expandedIDs.formUnion(expandedSelectionIDs(revealing: selectedIDs, in: nodes))
    }

    /// Returns a copy whose rows carry the identifiers that `identifier` returns, so UI tests
    /// can find a row without matching its localized title.
    ///
    /// The closure is called with the identifier of every row: leaves, expandable parents and
    /// every node inside them.
    ///
    /// - Parameter identifier: Returns a stable identifier for the row with that node
    ///   identifier, or `nil` to leave that row without one, which is also the default.
    public func rowAccessibilityIdentifier(_ identifier: @escaping (ID) -> String?) -> Self {
        var copy = self
        copy.rowIdentifier = identifier
        return copy
    }
}

// MARK: - Rows

/// The `List` of top-level rows.
///
/// A dedicated `View` type — rather than an inline `@ViewBuilder` property —
/// so SwiftUI can diff and update it independently of the search field above it.
private struct SelectionListRows<ID: Hashable>: View {
    let nodes: [SelectionNode<ID>]
    let context: SelectionListContext<ID>

    var body: some View {
        List {
            ForEach(nodes) { node in
                SelectionListNodeView(node: node, depth: 0, context: context)
            }
        }
    }
}

/// The state and callbacks every row of the list shares.
private struct SelectionListContext<ID: Hashable> {
    let selectedIDs: Set<ID>
    let expandedIDs: Set<ID>
    let isSearching: Bool
    let rowIdentifier: (ID) -> String?
    let onSelect: (ID) -> Void
    let onToggleExpansion: (ID) -> Void

    /// Whether `id`'s parent row is disclosed — explicitly expanded, or force-expanded while searching.
    func isExpanded(_ id: ID) -> Bool {
        isSearching || expandedIDs.contains(id)
    }
}

/// One node and, when it is a parent, everything below it: a selectable leaf, or an
/// expandable row whose children are each another `SelectionListNodeView`.
private struct SelectionListNodeView<ID: Hashable>: View {
    let node: SelectionNode<ID>
    let depth: Int
    let context: SelectionListContext<ID>

    @Environment(\.locale) private var locale

    var body: some View {
        if node.isLeaf {
            SelectionRow(
                title: node.title,
                subtitle: node.subtitle,
                leadingGlyph: node.leadingGlyph,
                isSelected: context.selectedIDs.contains(node.id),
                depth: depth,
                disclosure: nil,
                action: { context.onSelect(node.id) }
            )
            .modifier(ControlAccessibilityModifier(accessibility: .init(identifier: context.rowIdentifier(node.id))))
        } else {
            ExpandableNodeRow(progress: context.isExpanded(node.id) ? 1 : 0) {
                SelectionRow(
                    title: node.title,
                    subtitle: selectedSummary ?? node.subtitle,
                    leadingGlyph: node.leadingGlyph,
                    isSelected: false,
                    depth: depth,
                    disclosure: context.isExpanded(node.id),
                    action: { context.onToggleExpansion(node.id) }
                )
                .modifier(
                    ControlAccessibilityModifier(accessibility: .init(identifier: context.rowIdentifier(node.id))))
            } children: {
                SelectionListChildRows(node: node, depth: depth + 1, context: context)
            }
        }
    }

    private var selectedSummary: String? {
        let titles = selectedDescendantTitles(of: node, selectedIDs: context.selectedIDs)
        return titles.isEmpty ? nil : titles.formatted(.list(type: .and, width: .narrow).locale(locale))
    }
}

/// The indented child rows shown beneath an expanded parent, separated by hairline dividers.
///
/// A dedicated `View` type — rather than an inline `@ViewBuilder` method —
/// so SwiftUI can diff and update it independently of its parent row.
private struct SelectionListChildRows<ID: Hashable>: View {
    let node: SelectionNode<ID>
    let depth: Int
    let context: SelectionListContext<ID>

    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            ForEach(node.children) { child in
                ThemeDivider()
                    .padding(.leading, theme.spacing.twoUnits * CGFloat(depth))
                SelectionListNodeView(node: child, depth: depth, context: context)
            }
        }
    }
}

/// The "no results" placeholder overlaid on the list while a search yields no matches.
///
/// A dedicated `View` type — rather than an inline `@ViewBuilder` property —
/// so SwiftUI can diff and update it independently of the list beneath it.
private struct SelectionListEmptyState: View {
    let shouldShow: Bool
    let query: String

    var body: some View {
        if shouldShow {
            ContentUnavailableView.search(text: query)
        }
    }
}

private struct SelectionListStyle: ViewModifier {
    let grouped: Bool

    func body(content: Content) -> some View {
        #if os(iOS) || targetEnvironment(macCatalyst)
            if grouped {
                content.listStyle(.insetGrouped).scrollContentBackground(.automatic)
            } else {
                content.listStyle(.plain).scrollContentBackground(.hidden)
            }
        #else
            content.listStyle(.plain)
        #endif
    }
}
