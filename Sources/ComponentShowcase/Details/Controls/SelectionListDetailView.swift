import Components
import DesignSystem
import SwiftUI

struct SelectionListDetailView: View {
    @State private var inlineTitle = "Items"
    @State private var placeholder = "Find an item"
    @State private var searchable = true
    @State private var grouped = true
    @State private var empty = false
    @State private var isSinglePresented = false
    @State private var isMultiPresented = false
    @State private var category = "banana"
    @State private var tags: Set<String> = ["wifi", "pool"]
    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Inline configuration") {
                ShowcaseTextField("Title", text: $inlineTitle)
                ShowcaseTextField("Search placeholder", text: $placeholder)
                Toggle("Search", isOn: $searchable)
                Toggle("Grouped background", isOn: $grouped)
                Toggle("Empty collection", isOn: $empty)
                SelectionListContentView(
                    nodes: visible(Self.categories), selectedID: category,
                    isSearchable: searchable, searchPlaceholder: placeholder,
                    showsContainerBackground: grouped
                ) { category = $0 }
                .frame(height: 320)
            }
            ShowcaseSection("Single choice, nested") {
                Button("Category: \(category)") { isSinglePresented = true }
            }

            ShowcaseSection("Multiple choice") {
                Button("Tags: \(tags.count) selected") { isMultiPresented = true }
            }
        }
        .sheet(isPresented: $isSinglePresented) {
            SelectionListView(
                title: inlineTitle,
                nodes: visible(Self.categories),
                selectedID: category,
                isSearchable: searchable,
                searchPlaceholder: placeholder
            ) { id in
                category = id
                isSinglePresented = false
            }
        }
        .sheet(isPresented: $isMultiPresented) {
            SelectionListView(
                title: inlineTitle,
                nodes: visible(Self.tags),
                selectedIDs: tags,
                isSearchable: searchable,
                searchPlaceholder: placeholder
            ) { id in
                tags.formSymmetricDifference([id])
            }
        }
    }

    private func visible(_ nodes: [SelectionNode<String>]) -> [SelectionNode<String>] {
        empty ? [] : nodes
    }

    /// Nested data: expandable parents, one of them three levels deep, plus a selectable leaf.
    private static let categories: [SelectionNode<String>] = [
        .init(
            id: "fruit", title: "Fruit", leadingGlyph: "🍎",
            children: [
                .init(id: "apple", title: "Apple"),
                .init(id: "banana", title: "Banana"),
                .init(id: "mango", title: "Mango"),
                .init(
                    id: "citrus", title: "Citrus",
                    children: [
                        .init(id: "lemon", title: "Lemon"),
                        .init(id: "orange", title: "Orange"),
                    ]),
            ]),
        .init(
            id: "vegetable", title: "Vegetable", leadingGlyph: "🥦",
            children: [
                .init(id: "carrot", title: "Carrot"),
                .init(id: "spinach", title: "Spinach"),
            ]),
        .init(id: "water", title: "Water", leadingGlyph: "💧"),
    ]

    /// Flat data used for multiple-choice selection.
    private static let tags: [SelectionNode<String>] = [
        .init(id: "wifi", title: "Wi-Fi", leadingGlyph: "📶"),
        .init(id: "parking", title: "Parking", leadingGlyph: "🅿️"),
        .init(id: "pool", title: "Pool", leadingGlyph: "🏊"),
        .init(id: "gym", title: "Gym", leadingGlyph: "🏋️"),
        .init(id: "breakfast", title: "Breakfast", leadingGlyph: "🍳"),
    ]
}

#Preview {
    ScrollView {
        SelectionListDetailView()
            .padding()
    }
}
