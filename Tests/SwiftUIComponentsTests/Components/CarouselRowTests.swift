import SwiftUI
import Testing

@testable import Components

#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

// MARK: - itemWidth

@Test("itemWidth reserves the peek sliver and one spacing gap per visible item")
func itemWidthPeekReservesPeekAndSpacing() {
    let width = CarouselRowMath.itemWidth(
        viewportWidth: 390,
        sizing: .peek(visibleCount: 1, peek: 32),
        spacing: 16
    )
    // 390 - 32 (peek) - 16 (one gap) = 342
    #expect(width == 342)
}

@Test("itemWidth shrinks as more items become visible")
func itemWidthShrinksWithMoreVisibleItems() {
    let one = CarouselRowMath.itemWidth(viewportWidth: 390, sizing: .peek(visibleCount: 1), spacing: 16)
    let two = CarouselRowMath.itemWidth(viewportWidth: 390, sizing: .peek(visibleCount: 2), spacing: 16)
    let three = CarouselRowMath.itemWidth(viewportWidth: 390, sizing: .peek(visibleCount: 3), spacing: 16)
    #expect(one != nil && two != nil && three != nil)
    #expect(one! > two!)
    #expect(two! > three!)
}

@Test("itemWidth returns nil for a peeking row before the viewport is measured")
func itemWidthPeekUnmeasuredIsNil() {
    let width = CarouselRowMath.itemWidth(viewportWidth: 0, sizing: .peek(visibleCount: 1), spacing: 16)
    #expect(width == nil)
}

@Test("itemWidth returns the fixed width regardless of viewport")
func itemWidthFixedIsConstant() {
    #expect(CarouselRowMath.itemWidth(viewportWidth: 0, sizing: .fixedWidth(120), spacing: 16) == 120)
    #expect(CarouselRowMath.itemWidth(viewportWidth: 800, sizing: .fixedWidth(120), spacing: 16) == 120)
}

@Test("itemWidth returns nil for intrinsic sizing")
func itemWidthFitContentIsNil() {
    #expect(CarouselRowMath.itemWidth(viewportWidth: 390, sizing: .fitContent, spacing: 16) == nil)
}

@Test("peek clamps a visible count below one up to one")
func peekClampsVisibleCount() {
    let clamped = CarouselRowMath.itemWidth(viewportWidth: 390, sizing: .peek(visibleCount: 0), spacing: 16)
    let one = CarouselRowMath.itemWidth(viewportWidth: 390, sizing: .peek(visibleCount: 1), spacing: 16)
    #expect(clamped == one)
}

// MARK: - pageStride

@Test("pageStride matches the visible count for peeking rows and one otherwise")
func pageStrideMatchesSizing() {
    #expect(CarouselRowMath.pageStride(sizing: .peek(visibleCount: 3)) == 3)
    #expect(CarouselRowMath.pageStride(sizing: .fixedWidth(120)) == 1)
    #expect(CarouselRowMath.pageStride(sizing: .fitContent) == 1)
}

// MARK: - Construction

@MainActor
@Test("CarouselRow builds via every initializer")
func carouselRowConstruction() {
    _ = CarouselRow(1...5, id: \.self) { Text("\($0)") }
    _ = CarouselRow(CarouselTestItem.samples) { Text($0.title) }
    _ = CarouselRow(1...5, id: \.self) { value, index in
        Text("\(index): \(value)")
    }
    _ = CarouselRow(CarouselTestItem.samples, id: \.id) { item, index in
        Text("\(index): \(item.title)")
    }
    // empty → EmptyView path
    _ = CarouselRow([Int](), id: \.self) { Text("\($0)") }
}

@MainActor
@Test("Indexed CarouselRow content receives the collection position")
func carouselRowIndexedContentReceivesPosition() {
    let row = CarouselRow([3, 5], id: \.self) { _, index in
        Text(index.formatted())
    }

    render(row.content(5, 1))
}

// MARK: - Rendering (rows / rowHeight)

@MainActor
@Test("CarouselRow with a single row renders the LazyHStack lane")
func carouselRowSingleRowRendersLane() {
    render(CarouselRow(1...6, id: \.self) { value in Text("\(value)") })
}

@MainActor
@Test("CarouselRow with rows and rowHeight renders a bounded LazyHGrid lane")
func carouselRowMultiRowRendersGridLane() {
    render(
        CarouselRow(1...6, id: \.self, rows: 2, rowHeight: 80) { value in
            Text("\(value)")
        }
    )
}

@MainActor
@Test("CarouselRow renders fixed-width items with free-scroll snapping")
func carouselRowFixedWidthFreeSnappingRenders() {
    render(
        CarouselRow(1...6, id: \.self, sizing: .fixedWidth(120), snapping: .free) { value in
            Text("\(value)")
        }
    )
}

@MainActor
@Test("CarouselRow renders intrinsically-sized (fitContent) items")
func carouselRowFitContentRenders() {
    render(
        CarouselRow(1...6, id: \.self, sizing: .fitContent) { value in
            Text("\(value)")
        }
    )
}

@MainActor
@Test("The production accessibility handler updates the native target by full grid columns")
func stepScrollAdvancesToTarget() {
    var target: Int?
    let scrollContent = CarouselRowScrollContent(
        items: CarouselRowItems(base: Array(1...6), idKeyPath: \Int.self), sizing: .fitContent, spacing: 16,
        snapping: .free, rows: 2, rowHeight: 80, content: { value, _ in Text(value.formatted()) },
        scrollTarget: Binding(get: { target }, set: { target = $0 })
    )
    scrollContent.stepScroll(edge: .trailing)
    #expect(target == 3)
    scrollContent.stepScroll(edge: .trailing)
    #expect(target == 5)
    scrollContent.stepScroll(edge: .leading)
    #expect(target == 3)
}

// MARK: - Item numbering

@Test("Row items keep the collection's order, identity, and zero-based positions")
func rowItemsNumberTheCollection() {
    let slice = CarouselTestItem.samples[1...]
    let items = CarouselRowItems(base: slice, idKeyPath: \.id)
    #expect(items.map(\.id) == [2, 3])
    #expect(items.map(\.position) == [0, 1])
    #expect(items.map(\.element) == Array(slice))
}

@Test("Reading one row item reads only that element")
func rowItemsReadOnDemand() {
    let base = CountingCollection(count: 1_000)
    let items = CarouselRowItems(base: base, idKeyPath: \.self)
    #expect(items[500].position == 500)
    #expect(base.reads.count == 1)
}

/// Counts element reads.
private struct CountingCollection: RandomAccessCollection {
    final class Reads { var count = 0 }

    let count: Int
    let reads = Reads()
    var startIndex: Int { 0 }
    var endIndex: Int { count }

    subscript(position: Int) -> Int {
        reads.count += 1
        return position
    }
}

// MARK: - Fixtures

/// A minimal identifiable fixture reused across carousel tests.
struct CarouselTestItem: Identifiable, Hashable {
    let id: Int
    let title: String

    static let samples: [CarouselTestItem] = [
        CarouselTestItem(id: 1, title: "One"),
        CarouselTestItem(id: 2, title: "Two"),
        CarouselTestItem(id: 3, title: "Three"),
    ]
}

// MARK: - Helpers

/// Hosts `view` in a real platform view hierarchy and forces layout, so
/// container closures (e.g. `ScrollViewReader`, `GeometryReader`) actually run
/// instead of merely being stored for later. Attaches to an offscreen window
/// so lazy containers (`LazyHStack`/`LazyHGrid`) and draw-time modifiers
/// (`.overlay`, `.background`) fully realize their content, not just layout.
@MainActor
private func render<V: View>(_ view: V, size: CGSize = CGSize(width: 320, height: 200)) {
    #if canImport(UIKit)
        let hostingController = UIHostingController(rootView: view)
        hostingController.view.frame = CGRect(origin: .zero, size: size)
        let window = UIWindow(frame: hostingController.view.frame)
        window.rootViewController = hostingController
        window.isHidden = false
        window.makeKeyAndVisible()
        hostingController.view.setNeedsLayout()
        hostingController.view.layoutIfNeeded()
        RunLoop.current.run(until: Date())
    #elseif canImport(AppKit)
        let hostingController = NSHostingController(rootView: view)
        hostingController.view.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(
            contentRect: hostingController.view.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.contentViewController = hostingController
        window.orderFront(nil)
        hostingController.view.needsLayout = true
        hostingController.view.layoutSubtreeIfNeeded()
        hostingController.view.displayIfNeeded()
        RunLoop.current.run(until: Date())
    #else
        _ = view
    #endif
}

@Test("Multiple rows without a rowHeight fall back to one row instead of trapping")
@MainActor
func multipleRowsWithoutHeightFallsBack() {
    renderForCoverage(
        CarouselRow(1...6, id: \.self, rows: 3) { value in
            Text("\(value)")
        }
    )
}

@Test("Accessibility targets move by columns across multi-row and partial grids")
func carouselAccessibilityTargetsColumns() {
    #expect(CarouselRowMath.accessibilityTarget(current: 0, count: 7, rows: 2, columns: 1, direction: 1) == 2)
    #expect(CarouselRowMath.accessibilityTarget(current: 2, count: 7, rows: 2, columns: 1, direction: 1) == 4)
    #expect(CarouselRowMath.accessibilityTarget(current: 4, count: 7, rows: 2, columns: 1, direction: 1) == 6)
    #expect(CarouselRowMath.accessibilityTarget(current: 6, count: 7, rows: 2, columns: 1, direction: 1) == 6)
    #expect(CarouselRowMath.accessibilityTarget(current: 3, count: 7, rows: 2, columns: 2, direction: -1) == 0)
    #expect(CarouselRowMath.accessibilityTarget(current: 2, count: 7, rows: 1, columns: 1, direction: 1) == 3)
}
