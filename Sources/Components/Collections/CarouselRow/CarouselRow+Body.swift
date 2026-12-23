import DesignSystem
import OSLog
import SwiftUI

// MARK: - Scroll content

/// The horizontal scroll view, width tracking, edge fade, and accessibility scrolling for a
/// ``CarouselRow``.
struct CarouselRowScrollContent<Data, ID, Content>: View
where Data: RandomAccessCollection, ID: Hashable, Content: View {

    let items: CarouselRowItems<Data, ID>
    let sizing: CarouselItemSizing
    let spacing: CGFloat
    let snapping: CarouselSnapping
    let rows: Int
    let rowHeight: CGFloat?
    let content: (Data.Element, Int) -> Content

    @Binding var scrollTarget: ID?

    @State private var viewportWidth: CGFloat = 0
    @Environment(\.designTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    nonisolated private static var logger: Logger {
        Logger(subsystem: "com.swiftuicomponents", category: "CarouselRow")
    }

    private var isMissingRowHeight: Bool { rows > 1 && rowHeight == nil }

    var body: some View {
        ScrollView(.horizontal) {
            CarouselRowLane(
                items: items,
                rows: rows,
                rowHeight: rowHeight,
                spacing: spacing,
                sizing: sizing,
                viewportWidth: viewportWidth,
                content: content
            )
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .modifier(CarouselScrollSnappingModifier(snapping: snapping))
        .scrollPosition(id: $scrollTarget, anchor: .leading)
        .contentMargins(.horizontal, spacing, for: .scrollContent)
        .onGeometryChange(for: CGFloat.self) { geometry in
            geometry.size.width
        } action: { width in
            viewportWidth = width
        }
        .scrollEdgeFade()
        .accessibilityElement(children: .contain)
        .accessibilityScrollAction { edge in
            stepScroll(edge: edge)
        }
        .onChange(of: isMissingRowHeight, initial: true) { _, isMissing in
            guard isMissing else { return }
            Self.logger.fault(
                "CarouselRow needs a rowHeight when rows is \(rows, privacy: .public); showing one row."
            )
        }
    }

    /// Advances by visible columns from the native scroll target, including intrinsic-width items.
    ///
    /// Not `private` so tests can drive it directly rather than simulating a VoiceOver scroll.
    func stepScroll(edge: Edge) {
        guard !items.isEmpty else { return }
        let current = scrollTarget.flatMap { target in
            items.first { $0.id == target }?.position
        }
        let target = CarouselRowMath.accessibilityTarget(
            current: current ?? 0,
            count: items.count,
            rows: rowHeight == nil ? 1 : rows,
            columns: CarouselRowMath.pageStride(sizing: sizing),
            direction: ScrollLayoutMath.accessibilityStep(for: edge, layoutDirection: layoutDirection)
        )
        withAnimation(theme.motion.animation(reducingMotion: reduceMotion)) {
            scrollTarget = items[items.index(items.startIndex, offsetBy: target)].id
        }
    }
}

// MARK: - Scroll snapping

/// Applies the requested scroll-target behavior. `.free` leaves the row with
/// the platform's default momentum stop.
struct CarouselScrollSnappingModifier: ViewModifier {
    let snapping: CarouselSnapping

    func body(content: Content) -> some View {
        switch snapping {
        case .viewAligned:
            content.scrollTargetBehavior(.viewAligned)
        case .free:
            content
        }
    }
}

// MARK: - Lane

/// The scrollable content: a single `LazyHStack` lane, or a `LazyHGrid`
/// flowing items top-to-bottom across ``rows`` stacked rows. The grid needs
/// a bounded height, so it is only used when a `rowHeight` is supplied.
struct CarouselRowLane<Data, ID, ItemContent>: View
where Data: RandomAccessCollection, ID: Hashable, ItemContent: View {

    let items: CarouselRowItems<Data, ID>
    let rows: Int
    let rowHeight: CGFloat?
    let spacing: CGFloat
    let sizing: CarouselItemSizing
    let viewportWidth: CGFloat
    let content: (Data.Element, Int) -> ItemContent

    var body: some View {
        let itemWidth = CarouselRowMath.itemWidth(viewportWidth: viewportWidth, sizing: sizing, spacing: spacing)
        if rows > 1, let rowHeight {
            LazyHGrid(
                rows: Array(
                    repeating: GridItem(.fixed(rowHeight), spacing: spacing),
                    count: rows
                ),
                spacing: spacing
            ) {
                ForEach(items) { item in
                    CarouselRowItem(item: item, sizing: sizing, itemWidth: itemWidth, content: content)
                }
            }
            .frame(height: rowHeight * CGFloat(rows) + spacing * CGFloat(rows - 1))
        } else {
            LazyHStack(spacing: spacing) {
                ForEach(items) { item in
                    CarouselRowItem(item: item, sizing: sizing, itemWidth: itemWidth, content: content)
                }
            }
        }
    }
}

/// A single item, sized per ``CarouselItemSizing``. While the viewport is
/// unmeasured, a peeking item falls back to a container-relative frame so it
/// never collapses to zero width.
struct CarouselRowItem<Data: RandomAccessCollection, ID: Hashable, ItemContent: View>: View {

    let item: CarouselRowItems<Data, ID>.Element
    let sizing: CarouselItemSizing
    let itemWidth: CGFloat?
    let content: (Data.Element, Int) -> ItemContent

    var body: some View {
        Group {
            switch sizing.kind {
            case .fitContent:
                content(item.element, item.position)
            case .fixedWidth:
                content(item.element, item.position).frame(width: itemWidth ?? 0)
            case .peek:
                if let itemWidth {
                    content(item.element, item.position).frame(width: itemWidth)
                } else {
                    content(item.element, item.position).containerRelativeFrame(.horizontal)
                }
            }
        }
        .id(item.id)
    }
}

// MARK: - Preview

#Preview("Carousel Row") {
    let apps = Array(1...8)
    return PreviewContent { theme in
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.threeUnits) {
                Text("Peek — one item + sliver")
                    .designTextStyle(.headline)
                CarouselRow(apps, id: \.self, sizing: .peek(visibleCount: 1)) { value in
                    previewCard(value, theme: theme)
                }

                Text("Peek — two visible")
                    .designTextStyle(.headline)
                CarouselRow(apps, id: \.self, sizing: .peek(visibleCount: 2)) { value in
                    previewCard(value, theme: theme)
                }

                Text("Fixed width, free scroll")
                    .designTextStyle(.headline)
                CarouselRow(apps, id: \.self, sizing: .fixedWidth(120), snapping: .free) { value in
                    previewCard(value, theme: theme)
                }
            }
            .padding(.vertical, theme.spacing.twoUnits)
        }
    }
}

@MainActor
private func previewCard(_ value: Int, theme: any Theme) -> some View {
    RoundedRectangle(cornerRadius: theme.radius.oneAndHalfUnits, style: .continuous)
        .fill(theme.colors.containerSecondary)
        .frame(height: 140)
        .overlay {
            Text("\(value)")
                .designTextStyle(.title)
        }
}
