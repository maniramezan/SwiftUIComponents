import SwiftUI
import Testing

@testable import Components

// MARK: - Shelf construction

@MainActor
@Test("CarouselShelf builds data-backed and fully-custom shelves")
func carouselShelfConstruction() {
    _ = CarouselShelf("Featured", items: CarouselTestItem.samples) { Text($0.title) }
    _ = CarouselShelf("Keyed", items: [1, 2, 3], id: \.self) { Text("\($0)") }
    _ = CarouselShelf("Custom") { Text("Anything") }
}

@MainActor
@Test("CarouselShelf derives its identifier from the title")
func carouselShelfIDFromTitle() {
    let shelf = CarouselShelf("Top Free", items: CarouselTestItem.samples) { Text($0.title) }
    #expect(shelf.shelfID == AnyHashable("Top Free"))
}

@MainActor
@Test("CarouselShelf builds a multi-row grid with a custom title font")
func carouselShelfMultiRowWithTitleFont() {
    let shelf = CarouselShelf(
        "Multi-row",
        items: [1, 2, 3, 4],
        id: \.self,
        rows: 2,
        rowHeight: 80,
        titleFont: .largeTitle
    ) { Text("\($0)") }
    _ = shelf.makeShelf()
}

@MainActor
@Test("Identifiable-based CarouselShelf initializer forwards rows and titleFont")
func carouselShelfIdentifiableForwardsNewParameters() {
    let shelf = CarouselShelf(
        "Identifiable multi-row",
        items: CarouselTestItem.samples,
        rows: 2,
        rowHeight: 80,
        titleFont: .largeTitle
    ) { Text($0.title) }
    _ = shelf.makeShelf()
}

@MainActor
@Test("A shelf passes spacing and item positions through to its row")
func carouselShelfForwardsRowOptions() throws {
    var positions: Set<Int> = []
    var spacings: Set<CGFloat> = []
    for spacing in [0, 40] as [CGFloat] {
        var minX: CGFloat?
        renderForCoverage(
            CarouselShelf(
                "Options", items: ["a", "b"], id: \.self, sizing: .fixedWidth(60), spacing: spacing, snapping: .free
            ) { item, position in
                Color.red
                    .frame(height: 40)
                    .onGeometryChange(for: CGFloat.self) {
                        $0.frame(in: .scrollView).minX
                    } action: { value in
                        positions.insert(position)
                        if position == 1 { minX = value }
                    }
            }
            .makeShelf()
        )
        // The scroll view's space starts after the inset, leaving one 60-point item and one gap.
        spacings.insert(try #require(minX) - 60)
    }
    #expect(positions == [0, 1])
    #expect(spacings == [0, 40])
}

// MARK: - Result builder

@MainActor
@Test("A board collects one shelf per declaration, preserving order")
func boardCollectsShelvesInOrder() {
    let shelves = CarouselShelfBuilder.buildBlock(
        CarouselShelfBuilder.buildExpression(CarouselShelf("A", items: [1], id: \.self) { Text("\($0)") }),
        CarouselShelfBuilder.buildExpression(CarouselShelf("B", items: ["x"], id: \.self) { Text($0) }),
        CarouselShelfBuilder.buildExpression(CarouselShelf("C") { Text("custom") })
    )
    #expect(shelves.count == 3)
    #expect(shelves.map(\.shelfID) == [AnyHashable("A"), AnyHashable("B"), AnyHashable("C")])
}

@MainActor
@Test("buildOptional yields no shelves when the condition is false")
func builderOptionalEmpty() {
    #expect(CarouselShelfBuilder.buildOptional(nil).isEmpty)
    let present = CarouselShelfBuilder.buildOptional(
        [CarouselShelf("A", items: [1], id: \.self) { Text("\($0)") }]
    )
    #expect(present.count == 1)
}

@MainActor
@Test("buildEither passes each branch through unchanged")
func builderEitherBranches() {
    let first = CarouselShelfBuilder.buildEither(
        first: [CarouselShelf("A", items: [1], id: \.self) { Text("\($0)") }]
    )
    let second = CarouselShelfBuilder.buildEither(
        second: [CarouselShelf("B") { Text("b") }]
    )
    #expect(first.map(\.shelfID) == [AnyHashable("A")])
    #expect(second.map(\.shelfID) == [AnyHashable("B")])
}

@MainActor
@Test("buildArray flattens shelves produced by a loop")
func builderArrayFlattens() {
    let parts = (0..<3).map { index in
        [CarouselShelf("Shelf \(index)", items: [index], id: \.self) { Text("\($0)") }]
    }
    let flattened = CarouselShelfBuilder.buildArray(parts)
    #expect(flattened.count == 3)
}

// MARK: - Board / heterogeneous shelves

@MainActor
@Test("A board mixes shelves with different item types")
func boardMixesHeterogeneousShelves() {
    _ = CarouselBoard {
        CarouselShelf("Numbers", items: [1, 2, 3], id: \.self) { Text("\($0)") }
        CarouselShelf("Words", items: ["a", "b"], id: \.self) { Text($0) }
        CarouselShelf("Models", items: CarouselTestItem.samples) { Text($0.title) }
        CarouselShelf("Banner") { Color.clear }
    }
    _ = CarouselBoardContent {
        CarouselShelf("Numbers", items: [1, 2, 3], id: \.self) { Text("\($0)") }
    }
}

// MARK: - Shelf identity

@MainActor
@Test("Shelf identity follows shelfID, not position")
func shelfIdentityFollowsShelfID() {
    let withBanner = IdentifiedCarouselShelf.identify([
        CarouselShelf("Banner") { Color.clear },
        CarouselShelf("Featured") { Color.clear },
    ])
    let withoutBanner = IdentifiedCarouselShelf.identify([
        CarouselShelf("Featured") { Color.clear }
    ])
    // Removing the shelf above must not change the identity of the one below.
    #expect(withBanner[1].id == withoutBanner[0].id)
}

@MainActor
@Test("Shelves sharing a title still get distinct identities")
func duplicateShelfTitlesStayDistinct() {
    let ids = IdentifiedCarouselShelf.identify([
        CarouselShelf("Same") { Color.clear },
        CarouselShelf("Same") { Color.clear },
    ]).map(\.id)
    #expect(Set(ids).count == 2)
}

@MainActor
@Test("Explicit shelf identity survives title changes for every initializer")
func explicitShelfIDSurvivesTitleChanges() {
    let keyed = CarouselShelf("Original", shelfID: "stable", items: [1], id: \.self) { Text("\($0)") }
    let identifiable = CarouselShelf("Renamed", shelfID: "stable", items: CarouselTestItem.samples) {
        Text($0.title)
    }
    let custom = CarouselShelf("Localized", shelfID: "stable") { Color.clear }
    #expect(keyed.shelfID == identifiable.shelfID)
    #expect(identifiable.shelfID == custom.shelfID)
    let ids = IdentifiedCarouselShelf.identify([keyed])
    let renamedIDs = IdentifiedCarouselShelf.identify([custom])
    #expect(ids[0].id == renamedIDs[0].id)
}
