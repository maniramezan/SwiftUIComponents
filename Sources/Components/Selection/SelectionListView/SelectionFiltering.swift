import Foundation

/// Filters `nodes` against `query`, case-insensitively, preserving order, at every depth.
///
/// A node is kept whole when its own title or subtitle matches. Otherwise it is kept only if
/// some descendant matches, pruned to the branches that do. An empty or whitespace-only query
/// returns every node unchanged.
/// - Parameters:
///   - nodes: The root nodes to filter.
///   - query: The search text entered by the user.
/// - Returns: The matching nodes, with non-matching descendants removed where applicable.
nonisolated func filteredSelectionNodes<ID: Hashable>(
    _ nodes: [SelectionNode<ID>],
    query: String
) -> [SelectionNode<ID>] {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return nodes }
    return nodes.compactMap { node in
        if node.matches(trimmed) {
            return node
        }
        let matchingChildren = filteredSelectionNodes(node.children, query: trimmed)
        return matchingChildren.isEmpty ? nil : node.replacingChildren(matchingChildren)
    }
}

/// The identifiers of every parent with a selected node somewhere below it, so those parents
/// can start expanded.
nonisolated func expandedSelectionIDs<ID: Hashable>(
    revealing selectedIDs: Set<ID>,
    in nodes: [SelectionNode<ID>]
) -> Set<ID> {
    var expanded: Set<ID> = []
    for node in nodes where !selectedDescendantTitles(of: node, selectedIDs: selectedIDs).isEmpty {
        expanded.insert(node.id)
        expanded.formUnion(expandedSelectionIDs(revealing: selectedIDs, in: node.children))
    }
    return expanded
}

/// The titles of the selected nodes below `node`, in display order.
nonisolated func selectedDescendantTitles<ID: Hashable>(
    of node: SelectionNode<ID>,
    selectedIDs: Set<ID>
) -> [String] {
    node.children.flatMap { child in
        (selectedIDs.contains(child.id) ? [child.title] : [])
            + selectedDescendantTitles(of: child, selectedIDs: selectedIDs)
    }
}
