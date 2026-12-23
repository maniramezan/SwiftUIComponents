import SwiftUI
import Testing

@testable import Components

#if canImport(AppKit)
    import AppKit
    import TestCommonsUI
#endif

/// Geometry of a 200-point viewport over 600 points of content with 16- and 30-point insets.
private func insetGeometry(offset: CGFloat, axis: Axis = .horizontal) -> ScrollGeometry {
    let isHorizontal = axis == .horizontal
    return ScrollGeometry(
        contentOffset: isHorizontal ? CGPoint(x: offset, y: 0) : CGPoint(x: 0, y: offset),
        contentSize: isHorizontal ? CGSize(width: 600, height: 50) : CGSize(width: 50, height: 600),
        contentInsets: isHorizontal
            ? EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 30)
            : EdgeInsets(top: 16, leading: 0, bottom: 30, trailing: 0),
        containerSize: isHorizontal ? CGSize(width: 154, height: 50) : CGSize(width: 50, height: 154)
    )
}

@Suite("Scroll edge overflow")
struct ScrollEdgeOverflowTests {
    private func plainOverflow(
        offset: CGFloat, content: CGFloat, viewport: CGFloat = 300, layoutDirection: LayoutDirection = .leftToRight
    ) -> ScrollEdgeOverflow {
        ScrollLayoutMath.edgeOverflow(
            in: ScrollGeometry(
                contentOffset: CGPoint(x: offset, y: 0), contentSize: CGSize(width: content, height: 50),
                contentInsets: EdgeInsets(), containerSize: CGSize(width: viewport, height: 50)
            ),
            axis: .horizontal, layoutDirection: layoutDirection
        )
    }

    @Test("Content that fits never overflows, even while rubber-banding", arguments: [-20, 0, 20])
    func fittingContent(offset: CGFloat) {
        #expect(plainOverflow(offset: offset, content: 200) == ScrollEdgeOverflow())
    }

    @Test("Overflow follows the scroll position", arguments: [LayoutDirection.leftToRight, .rightToLeft])
    func scrollPositions(layoutDirection: LayoutDirection) {
        let start = plainOverflow(offset: 0, content: 600, layoutDirection: layoutDirection)
        let middle = plainOverflow(offset: 150, content: 600, layoutDirection: layoutDirection)
        let end = plainOverflow(offset: 300, content: 600, layoutDirection: layoutDirection)

        #expect(start == ScrollEdgeOverflow(start: false, end: true))
        #expect(middle == ScrollEdgeOverflow(start: true, end: true))
        #expect(end == ScrollEdgeOverflow(start: true, end: false))
    }

    @Test("Sub-pixel offsets do not count as overflow")
    func threshold() {
        #expect(plainOverflow(offset: 0.5, content: 600) == ScrollEdgeOverflow(start: false, end: true))
        #expect(plainOverflow(offset: 299.5, content: 600) == ScrollEdgeOverflow(start: true, end: false))
    }

    @Test("Both ends clear at the limits of an inset scroll view", arguments: [Axis.horizontal, .vertical])
    func insetLimits(axis: Axis) {
        let start = ScrollLayoutMath.edgeOverflow(
            in: insetGeometry(offset: -16, axis: axis), axis: axis, layoutDirection: .leftToRight)
        let end = ScrollLayoutMath.edgeOverflow(
            in: insetGeometry(offset: 430, axis: axis), axis: axis, layoutDirection: .leftToRight)

        #expect(start == ScrollEdgeOverflow(start: false, end: true))
        #expect(end == ScrollEdgeOverflow(start: true, end: false))
    }

    @Test("Scrolling within an empty inset clips nothing")
    func scrollingInsideInset() {
        let overflow = ScrollLayoutMath.edgeOverflow(
            in: insetGeometry(offset: -4), axis: .horizontal, layoutDirection: .leftToRight)
        #expect(overflow.start == false)
    }
}

@Suite("Accessibility scroll steps")
struct ScrollAccessibilityStepTests {
    @Test("Leading and trailing flip in right-to-left layouts")
    func horizontalEdges() {
        #expect(ScrollLayoutMath.accessibilityStep(for: .leading, layoutDirection: .leftToRight) == -1)
        #expect(ScrollLayoutMath.accessibilityStep(for: .trailing, layoutDirection: .leftToRight) == 1)
        #expect(ScrollLayoutMath.accessibilityStep(for: .leading, layoutDirection: .rightToLeft) == 1)
        #expect(ScrollLayoutMath.accessibilityStep(for: .trailing, layoutDirection: .rightToLeft) == -1)
    }
}

#if canImport(AppKit)
    /// Red content over a blue background: where the content fades, blue shows through.
    @MainActor
    @Suite("Scroll edge fade rendering", .serialized)
    struct ScrollEdgeFadeRenderingTests {
        private static let size = CGSize(width: 200, height: 50)

        private struct InsetRow: View {
            let scrollsToEnd: Bool

            var body: some View {
                ScrollViewReader { proxy in
                    ScrollView(.horizontal) {
                        HStack(spacing: 0) {
                            ForEach(0..<10, id: \.self) { index in
                                Color.red.frame(width: 60, height: 50).id(index)
                            }
                        }
                    }
                    .contentMargins(
                        .horizontal, EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 30), for: .scrollContent
                    )
                    .scrollIndicators(.hidden)
                    .scrollEdgeFade()
                    .onAppear {
                        if scrollsToEnd {
                            proxy.scrollTo(9, anchor: .trailing)
                        }
                    }
                }
                .background(Color.blue)
            }
        }

        /// The red share, from 0 to 1, at a distance from the leading or trailing edge.
        private func contentAlpha(
            in bitmap: NSBitmapImageRep, distance: Int, from edge: HorizontalEdge, layoutDirection: LayoutDirection
        ) throws -> CGFloat {
            let isLeft = (edge == .leading) == (layoutDirection == .leftToRight)
            let column = isLeft ? distance : bitmap.pixelsWide - 1 - distance
            let color = try #require(bitmap.colorAt(x: column, y: bitmap.pixelsHigh / 2))
            return color.redComponent / (color.redComponent + color.blueComponent)
        }

        @Test(
            "Only the clipped end fades, in both layout directions",
            arguments: [LayoutDirection.leftToRight, .rightToLeft], [false, true]
        )
        func fadesClippedEnd(layoutDirection: LayoutDirection, scrollsToEnd: Bool) throws {
            let hosted = HostedView(
                InsetRow(scrollsToEnd: scrollsToEnd).environment(\.layoutDirection, layoutDirection),
                size: Self.size, scale: 1
            )
            defer { hosted.close() }
            #expect(hosted.waitForStableRender())
            let png = try #require(hosted.renderPNG())
            let bitmap = try #require(NSBitmapImageRep(data: png))
            let clipped: HorizontalEdge = scrollsToEnd ? .leading : .trailing
            let resting: HorizontalEdge = scrollsToEnd ? .trailing : .leading
            let inset = scrollsToEnd ? 30 : 16

            let outer = try contentAlpha(in: bitmap, distance: 1, from: clipped, layoutDirection: layoutDirection)
            let inner = try contentAlpha(in: bitmap, distance: 28, from: clipped, layoutDirection: layoutDirection)
            let unfaded = try contentAlpha(
                in: bitmap, distance: inset + 1, from: resting, layoutDirection: layoutDirection)
            let middle = try contentAlpha(in: bitmap, distance: 100, from: clipped, layoutDirection: layoutDirection)

            #expect(outer < 0.2)
            #expect(inner > 0.6)
            #expect(abs(unfaded - middle) < 0.02)
        }

        @Test("Content drawn past the safe area stays visible and fades at the outer edge")
        func reachesPastSafeArea() throws {
            let hosted = HostedView(
                InsetRow(scrollsToEnd: false)
                    .safeAreaPadding(.horizontal, 60)
                    .background(Color.blue),
                size: Self.size, scale: 1
            )
            defer { hosted.close() }
            #expect(hosted.waitForStableRender())
            let png = try #require(hosted.renderPNG())
            let bitmap = try #require(NSBitmapImageRep(data: png))

            let outer = try contentAlpha(in: bitmap, distance: 1, from: .trailing, layoutDirection: .leftToRight)
            let inSafeArea = try contentAlpha(in: bitmap, distance: 45, from: .trailing, layoutDirection: .leftToRight)
            let middle = try contentAlpha(in: bitmap, distance: 90, from: .trailing, layoutDirection: .leftToRight)
            #expect(outer < 0.2)
            #expect(middle > 0.6)
            #expect(abs(inSafeArea - middle) < 0.02)
        }
    }
#endif
