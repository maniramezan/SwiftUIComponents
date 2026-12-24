import SwiftUI
import TestCommonsUI
import Testing

@testable import Components
@testable import DesignSystem

// MARK: - Fixtures

private struct PagedFixturePage: Hashable, Identifiable {
    let id: Int
    let title: String
}

private func makePages(_ count: Int) -> [PagedFixturePage] {
    (0..<count).map { PagedFixturePage(id: $0, title: "Page \($0)") }
}

/// Builds the pager's content outside `TitledPageView`, so a test can drive it and its scroll state.
@MainActor
private func makePagedContent(
    _ pages: [PagedFixturePage],
    selection: Binding<Int>,
    scroll: TitledPageScrollState = TitledPageScrollState()
) -> TitledPageViewPagedContent<PagedFixturePage, Int, Text, EmptyView, EmptyView> {
    TitledPageViewPagedContent(
        collection: TitledPageCollection(pages, id: \.id, title: \.title),
        titleAlignment: .automatic, indicatorStyle: .dots, customTitle: nil, customFooter: nil,
        content: { Text($0.title) }, scroll: scroll, selection: selection
    )
}

/// Keeps the pages in their scroll view when the machine running the tests has Reduce Motion on,
/// which would otherwise swap in the crossfade.
private let scrollingPagesStyle = PaginationStyle(reduceMotionUsesCrossfade: false)

// MARK: - progress

private func pagerGeometry(offset: CGFloat, width: CGFloat = 200, insets: EdgeInsets = EdgeInsets()) -> ScrollGeometry {
    ScrollGeometry(
        contentOffset: CGPoint(x: offset, y: 0), contentSize: CGSize(width: width * 4, height: 50),
        contentInsets: insets, containerSize: CGSize(width: width, height: 50)
    )
}

@Test("progress is zero before the scroll view has a width")
func progressIsZeroForUnmeasuredViewport() {
    let geometry = pagerGeometry(offset: 250, width: 0)
    #expect(TitledPageViewMath.progress(in: geometry, layoutDirection: .leftToRight) == 0)
}

@Test("progress counts page widths in both directions", arguments: [LayoutDirection.leftToRight, .rightToLeft])
func progressDividesOffsetByViewport(layoutDirection: LayoutDirection) {
    #expect(TitledPageViewMath.progress(in: pagerGeometry(offset: 0), layoutDirection: layoutDirection) == 0)
    #expect(TitledPageViewMath.progress(in: pagerGeometry(offset: 300), layoutDirection: layoutDirection) == 1.5)
}

@Test("Content insets do not shift progress")
func progressIgnoresInsets() {
    let insets = EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 30)
    let first = pagerGeometry(offset: -20, insets: insets)
    let second = pagerGeometry(offset: 180, insets: insets)
    #expect(TitledPageViewMath.progress(in: first, layoutDirection: .leftToRight) == 0)
    #expect(TitledPageViewMath.progress(in: second, layoutDirection: .leftToRight) == 1)
    // Right-to-left offsets are reported too large by the total inset.
    let mirrored = pagerGeometry(offset: 30, insets: insets)
    #expect(TitledPageViewMath.progress(in: mirrored, layoutDirection: .rightToLeft) == 0)
}

@Test("The bar thumb travels from the start to the end of the track and no further")
func barThumbOffsetStaysOnTrack() {
    #expect(TitledPageViewMath.barThumbOffset(progress: 0, count: 5, travel: 200) == 0)
    #expect(TitledPageViewMath.barThumbOffset(progress: 2, count: 5, travel: 200) == 100)
    #expect(TitledPageViewMath.barThumbOffset(progress: 4, count: 5, travel: 200) == 200)
    #expect(TitledPageViewMath.barThumbOffset(progress: -0.5, count: 5, travel: 200) == 0)
    #expect(TitledPageViewMath.barThumbOffset(progress: 4.5, count: 5, travel: 200) == 200)
    #expect(TitledPageViewMath.barThumbOffset(progress: 1, count: 1, travel: 200) == 0)
}

@Test("A lone title honors an explicit alignment and otherwise rests by page count")
func restingTitleAlignment() {
    #expect(TitledPageViewMath.restingTitleAlignment(for: .automatic, pageCount: 1) == .leading)
    #expect(TitledPageViewMath.restingTitleAlignment(for: .automatic, pageCount: 3) == .center)
    #expect(TitledPageViewMath.restingTitleAlignment(for: .leading, pageCount: 3) == .leading)
    #expect(TitledPageViewMath.restingTitleAlignment(for: .trailing, pageCount: 1) == .trailing)
}

// MARK: - Page dots

private func dotsLayout(count: Int, activeIndex: Int = 0, width: CGFloat = 320) -> TitledPageDotsLayout {
    TitledPageDotsLayout(
        count: count, activeIndex: activeIndex, availableWidth: width, minimumPitch: 24, maximumPitch: 48)
}

@Test("A few dots keep their full spacing, and more dots move closer together")
func dotsSpacing() {
    #expect(dotsLayout(count: 4).pages == 0..<4)
    #expect(dotsLayout(count: 4).pitch == 48)
    #expect(dotsLayout(count: 10).pages == 0..<10)
    #expect(dotsLayout(count: 10).pitch == 32)
}

@Test("Dots always fit and always include the active page", arguments: [1, 4, 13, 14, 40, 500], [10, 100, 320, 1_000])
func dotsFit(count: Int, width: CGFloat) {
    for activeIndex in 0..<count {
        let layout = dotsLayout(count: count, activeIndex: activeIndex, width: width)
        #expect(layout.pitch * CGFloat(layout.pages.count) <= width + 0.001)
        #expect(layout.pages.contains(activeIndex))
        #expect(layout.pages.upperBound <= count)
    }
}

@Test("Only an end with left-out pages is marked")
func dotsMarkHiddenPages() {
    let start = dotsLayout(count: 40, activeIndex: 0)
    #expect(!start.hidesPages(beyond: start.pages.lowerBound))
    #expect(start.hidesPages(beyond: start.pages.upperBound - 1))
    let middle = dotsLayout(count: 40, activeIndex: 20)
    #expect(middle.hidesPages(beyond: middle.pages.lowerBound))
    #expect(!middle.hidesPages(beyond: 20))
    let end = dotsLayout(count: 40, activeIndex: 39)
    #expect(!end.hidesPages(beyond: 39))
}

@Test("A width that is not measured yet, or no pages, is safe")
func dotsDegenerateInput() {
    #expect(dotsLayout(count: 5, width: 0).pages == 0..<1)
    #expect(dotsLayout(count: 0).pages.isEmpty)
}

// MARK: - stepIndex

@Test("stepIndex returns starting index when count is zero")
func stepIndexHandlesEmptyCollection() {
    let result = TitledPageViewMath.stepIndex(
        by: 3,
        from: 0,
        count: 0
    )
    #expect(result == 0)
}

@Test("stepIndex clamps to upper bound")
func stepIndexClampsAtUpperBound() {
    let result = TitledPageViewMath.stepIndex(
        by: +5,
        from: 4,
        count: 5
    )
    #expect(result == 4)
}

@Test("stepIndex clamps to lower bound")
func stepIndexClampsAtLowerBound() {
    let result = TitledPageViewMath.stepIndex(
        by: -5,
        from: 0,
        count: 5
    )
    #expect(result == 0)
}

@Test("stepIndex advances by signed delta")
func stepIndexAdvancesBySignedDelta() {
    let plus = TitledPageViewMath.stepIndex(by: +1, from: 1, count: 5)
    let minus = TitledPageViewMath.stepIndex(by: -1, from: 1, count: 5)
    #expect(plus == 2)
    #expect(minus == 0)
}

// MARK: - shouldShowIndicator

@Test("shouldShowIndicator is false for the hidden style regardless of count")
func shouldShowIndicatorHiddenAlwaysFalse() {
    #expect(
        TitledPageViewMath.shouldShowIndicator(
            count: 5,
            style: .hidden
        ) == false
    )
    #expect(
        TitledPageViewMath.shouldShowIndicator(
            count: 0,
            style: .hidden
        ) == false
    )
}

@Test("shouldShowIndicator is false when there is only a single page")
func shouldShowIndicatorHidesForSinglePage() {
    #expect(
        TitledPageViewMath.shouldShowIndicator(
            count: 1,
            style: .dots
        ) == false
    )
    #expect(
        TitledPageViewMath.shouldShowIndicator(
            count: 1,
            style: .bar
        ) == false
    )
}

@Test("shouldShowIndicator is true for multiple pages with a visible style")
func shouldShowIndicatorShowsForMultiplePages() {
    #expect(
        TitledPageViewMath.shouldShowIndicator(
            count: 4,
            style: .dots
        ) == true
    )
    #expect(
        TitledPageViewMath.shouldShowIndicator(
            count: 4,
            style: .bar
        ) == true
    )
}

// MARK: - TitledPageViewMath.slotWidth / slotStride / leadingPadding

@Test("Bidirectional layout leaves room for two peeks and two gaps")
func bidirectionalSlotWidthAndStride() {
    let width = TitledPageViewMath.slotWidth(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .bidirectional))
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .bidirectional))
    let padding = TitledPageViewMath.headerLeadingPadding(
        peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .bidirectional))
    // 400 − 2×40 − 2×16 = 288
    #expect(width == 288)
    // 288 + 16 = 304
    #expect(stride == 304)
    // leading padding = peek + gap = 56
    #expect(padding == 56)
}

@Test("Unidirectional layout reserves a single peek plus gap on the trailing edge")
func unidirectionalSlotWidthAndStride() {
    let width = TitledPageViewMath.slotWidth(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .unidirectional))
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .unidirectional))
    let padding = TitledPageViewMath.headerLeadingPadding(
        peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .unidirectional))
    // 400 − 40 − 16 = 344
    #expect(width == 344)
    // 344 + 16 = 360
    #expect(stride == 360)
    // unidirectional has no leading padding — slot 0 starts at the leading edge
    #expect(padding == 0)
}

@Test("None peek mode fills the viewport with each slot and uses no gap")
func noneSlotWidthAndStride() {
    let width = TitledPageViewMath.slotWidth(
        viewportWidth: 400, peek: 0, gap: 0, layout: TitledPageViewMath.titleLayout(for: .none))
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 0, gap: 0, layout: TitledPageViewMath.titleLayout(for: .none))
    let padding = TitledPageViewMath.headerLeadingPadding(
        peek: 0, gap: 0, layout: TitledPageViewMath.titleLayout(for: .none))
    #expect(width == 400)
    #expect(stride == 400)
    #expect(padding == 0)
}

@Test("Trailing title layout reserves a single peek on the leading edge")
func trailingTitleLayoutSlotWidthAndStride() {
    let width = TitledPageViewMath.slotWidth(viewportWidth: 400, peek: 40, gap: 16, layout: .trailing)
    let stride = TitledPageViewMath.slotStride(viewportWidth: 400, peek: 40, gap: 16, layout: .trailing)
    let padding = TitledPageViewMath.headerLeadingPadding(peek: 40, gap: 16, layout: .trailing)
    #expect(width == 344)
    #expect(stride == 360)
    #expect(padding == 56)
}

@Test("Center title layout peeks adjacent titles symmetrically like bidirectional")
func centerTitleLayoutSlotWidthAndStride() {
    let width = TitledPageViewMath.slotWidth(viewportWidth: 400, peek: 40, gap: 16, layout: .center)
    let stride = TitledPageViewMath.slotStride(viewportWidth: 400, peek: 40, gap: 16, layout: .center)
    let padding = TitledPageViewMath.headerLeadingPadding(peek: 40, gap: 16, layout: .center)
    // width = 400 − 2×peek − 2×gap = 400 − 80 − 32 = 288
    #expect(width == 288)
    // stride = slotWidth + gap = 288 + 16 = 304
    #expect(stride == 304)
    // leadingPadding = peek + gap = 40 + 16 = 56
    #expect(padding == 56)
}

@Test("slotWidth clamps to zero when the viewport is too small for the peek and gap")
func slotWidthClampsToZeroForTinyViewport() {
    let width = TitledPageViewMath.slotWidth(
        viewportWidth: 50, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .bidirectional))
    #expect(width == 0)
}

// MARK: - TitledPageViewMath.headerOffset

@Test("Header offset is zero at progress zero for every peek mode")
func headerOffsetZeroAtZeroProgress() {
    for direction in PaginationPeekDirection.allCases {
        let stride = TitledPageViewMath.slotStride(
            viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: direction))
        let offset = TitledPageViewMath.headerOffset(progress: 0, stride: stride)
        #expect(offset == 0, "expected 0 offset at progress=0 for \(direction)")
    }
}

@Test("Bidirectional header offset at progress one equals negative stride")
func bidirectionalFullProgress() {
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .bidirectional))
    let offset = TitledPageViewMath.headerOffset(progress: 1, stride: stride)
    #expect(offset == -304)
}

@Test("Unidirectional header offset at progress one equals negative stride")
func unidirectionalFullProgress() {
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .unidirectional))
    let offset = TitledPageViewMath.headerOffset(progress: 1, stride: stride)
    #expect(offset == -360)
}

@Test("None header offset at progress one equals negative viewport width")
func noneFullProgress() {
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 0, gap: 0, layout: TitledPageViewMath.titleLayout(for: .none))
    let offset = TitledPageViewMath.headerOffset(progress: 1, stride: stride)
    #expect(offset == -400)
}

// The header offset is direction-agnostic: it is always computed in the
// natural (pre-mirroring) coordinate space. SwiftUI mirrors `offset(x:)` in
// RTL automatically, so the header must not flip the sign itself.
@Test("Header offset does not depend on layout direction")
func headerOffsetIsDirectionAgnostic() {
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .bidirectional))
    #expect(TitledPageViewMath.headerOffset(progress: 1, stride: stride) == -304)
}

@Test("Header offset is linear in progress")
func headerOffsetLinearInProgress() {
    let stride = TitledPageViewMath.slotStride(
        viewportWidth: 400, peek: 40, gap: 16, layout: TitledPageViewMath.titleLayout(for: .bidirectional))
    let offsets: [(CGFloat, CGFloat)] = [
        (0.0, 0),
        (0.25, -76),
        (0.5, -152),
        (0.75, -228),
        (1.0, -304),
    ]
    for (progress, expected) in offsets {
        let value = TitledPageViewMath.headerOffset(progress: progress, stride: stride)
        #expect(abs(value - expected) < 0.0001, "progress=\(progress) → \(value), expected \(expected)")
    }
}

// MARK: - TitledPageViewMath.effectivePeek

@Test("Effective peek collapses to zero under Reduce Motion when crossfade is enabled")
func effectivePeekCollapsesUnderReduceMotion() {
    let value = TitledPageViewMath.effectivePeek(
        configured: 40,
        direction: .bidirectional,
        reduceMotion: true,
        usesCrossfade: true
    )
    #expect(value == 0)
}

@Test("Effective peek is preserved when Reduce Motion is off")
func effectivePeekPreservedWithoutReduceMotion() {
    let value = TitledPageViewMath.effectivePeek(
        configured: 40,
        direction: .bidirectional,
        reduceMotion: false,
        usesCrossfade: true
    )
    #expect(value == 40)
}

@Test("Effective peek respects the .none direction regardless of configuration")
func effectivePeekIsZeroForNoneDirection() {
    let value = TitledPageViewMath.effectivePeek(
        configured: 40,
        direction: .none,
        reduceMotion: false,
        usesCrossfade: true
    )
    #expect(value == 0)
}

@Test("Effective peek preserves configured value under Reduce Motion when crossfade is opted out")
func effectivePeekHonorsCrossfadeOptOut() {
    let value = TitledPageViewMath.effectivePeek(
        configured: 40,
        direction: .bidirectional,
        reduceMotion: true,
        usesCrossfade: false
    )
    #expect(value == 40)
}

// MARK: - resolveStyle

@Test("resolveStyle falls back to theme tokens when overrides are nil")
@MainActor
func resolveStyleFallsBackToTheme() {
    let theme = DefaultTheme()
    let resolved = TitledPageViewMath.resolveStyle(
        override: PaginationStyle(),
        theme: theme
    )
    #expect(resolved.peekDirection == .bidirectional)
    #expect(resolved.peekWidth == theme.spacing.fiveUnits)
    #expect(resolved.headerSpacing == theme.spacing.twoUnits)
    #expect(resolved.titleGap == theme.spacing.twoUnits)
    #expect(resolved.reduceMotionUsesCrossfade == true)
    #expect(resolved.titleAlignment == .automatic)
    #expect(resolved.titleLeadingPadding == nil)
}

@Test("resolveStyle passes titleLeadingPadding through when set")
@MainActor
func resolveStylePassesThroughTitleLeadingPadding() {
    let theme = DefaultTheme()
    let override = PaginationStyle(titleLeadingPadding: 24)
    let resolved = TitledPageViewMath.resolveStyle(
        override: override,
        theme: theme
    )
    #expect(resolved.titleLeadingPadding == 24)
}

@Test("resolveStyle prefers explicit overrides over theme tokens")
@MainActor
func resolveStylePrefersOverrides() {
    let theme = DefaultTheme()
    var override = PaginationStyle()
    override.peekDirection = .unidirectional
    override.peekWidth = 12
    override.headerSpacing = 7
    override.titleGap = 5
    override.titleAlignment = .trailing
    override.reduceMotionUsesCrossfade = false
    override.titleLeadingPadding = 32

    let resolved = TitledPageViewMath.resolveStyle(
        override: override,
        theme: theme
    )
    #expect(resolved.peekDirection == .unidirectional)
    #expect(resolved.peekWidth == 12)
    #expect(resolved.headerSpacing == 7)
    #expect(resolved.titleGap == 5)
    #expect(resolved.titleAlignment == .trailing)
    #expect(resolved.reduceMotionUsesCrossfade == false)
    #expect(resolved.titleLeadingPadding == 32)
}

@Test("resolveStyle prefers explicit title alignment passed to the view")
@MainActor
func resolveStylePrefersViewTitleAlignment() {
    let theme = DefaultTheme()
    var override = PaginationStyle()
    override.titleAlignment = .leading

    let resolved = TitledPageViewMath.resolveStyle(
        override: override,
        theme: theme,
        titleAlignment: .center
    )

    #expect(resolved.titleAlignment == .center)
}

// MARK: - API construction smoke tests

@Test("TitledPageView is constructible with a KeyPath-based id")
@MainActor
func designPagedViewConstructibleWithKeyPathID() {
    let pages = makePages(3)
    var selected = pages[0].id
    let binding = Binding(get: { selected }, set: { selected = $0 })
    _ = TitledPageView(
        pages,
        selection: binding,
        id: \PagedFixturePage.id,
        title: \PagedFixturePage.title
    ) { page in
        Text(page.title)
    }
}

@Test("TitledPageView Identifiable convenience initializer compiles and runs")
@MainActor
func designPagedViewConstructibleWithIdentifiableConvenience() {
    let pages = makePages(4)
    var selected = pages[1].id
    let binding = Binding(get: { selected }, set: { selected = $0 })
    _ = TitledPageView(
        pages,
        selection: binding,
        title: \PagedFixturePage.title
    ) { page in
        Text(page.title)
    }
}

@Test("Modifiers keep each other's values and win over the inherited title alignment")
@MainActor
func pagerModifiersCompose() {
    let pager = TitledPageView(makePages(2), selection: .constant(0), title: \.title) { Text($0.title) }
    #expect(pager.alignment == .automatic)
    #expect(pager.indicator == .dots)

    let customized =
        pager
        .titleAlignment(.trailing)
        .indicatorStyle(.bar)
        .titleContent { Text($0.currentTitle) }
        .footerContent { Text($0.pageCount.formatted()) }
    #expect(customized.alignment == .trailing)
    #expect(customized.indicator == .bar)
    #expect(customized.customTitle != nil)
    #expect(customized.customFooter != nil)
    #expect(customized.indicatorStyle(.hidden).customTitle != nil)
}

@Test("designPaginationStyle modifier returns a configured view")
@MainActor
func designPaginationStyleModifierApplies() {
    var style = PaginationStyle()
    style.peekDirection = .unidirectional
    style.indicatorActiveColor = .orange

    let view = Color.clear.designPaginationStyle(style)
    // smoke: must compile and produce a valid View
    _ = view
}

@Test("PaginationStyle titleLeadingPadding initializer overload compiles")
@MainActor
func paginationStyleTitleLeadingPaddingInitCompiles() {
    let style = PaginationStyle(titleLeadingPadding: 20)
    #expect(style.titleLeadingPadding == 20)

    let styleNil = PaginationStyle()
    #expect(styleNil.titleLeadingPadding == nil)
}

// MARK: - Rendering (TitledPageViewPagedContent, TitledPageViewPagesScrollView, indicators)

@Test("Multi-page view with dots renders the header, scroll view, and dots indicator")
@MainActor
func multiPageWithDotsRenders() {
    let pages = makePages(3)
    let binding = Binding(get: { pages[0].id }, set: { _ in })
    renderForCoverage(
        TitledPageView(pages, selection: binding, title: \PagedFixturePage.title) { page in
            Text(page.title)
        }
        .indicatorStyle(.dots)
    )
}

@Test("Multi-page view with a bar indicator renders the bar branch")
@MainActor
func multiPageWithBarRenders() {
    let pages = makePages(3)
    let binding = Binding(get: { pages[1].id }, set: { _ in })
    renderForCoverage(
        TitledPageView(pages, selection: binding, title: \PagedFixturePage.title) { page in
            Text(page.title)
        }
        .indicatorStyle(.bar)
    )
}

@Test("Single-page view renders the single-title branch and hidden indicator")
@MainActor
func singlePageRenders() {
    let pages = makePages(1)
    let binding = Binding(get: { pages[0].id }, set: { _ in })
    renderForCoverage(
        TitledPageView(pages, selection: binding, title: \PagedFixturePage.title) { page in
            Text(page.title)
        }
    )
}

@Test("Unidirectional peek direction keeps all pages available")
@MainActor
func unidirectionalPeekRenders() {
    let pages = makePages(4)
    let binding = Binding(get: { pages[1].id }, set: { _ in })
    renderForCoverage(
        TitledPageView(pages, selection: binding, title: \PagedFixturePage.title) { page in
            Text(page.title)
        }
        .designPaginationStyle(.init(peekDirection: .unidirectional))
    )
}

@Test("Custom title and footer builders render instead of the defaults")
@MainActor
func customTitleAndFooterRender() {
    let pages = makePages(3)
    let binding = Binding(get: { pages[0].id }, set: { _ in })
    renderForCoverage(
        TitledPageView(
            pages,
            selection: binding,
            title: \PagedFixturePage.title
        ) { page in
            Text(page.title)
        }
        .titleContent { context in
            Text(context.currentTitle)
        }
        .footerContent { context in
            Text(context.progress.formatted())
        }
    )
}

@Test("Right-to-left layout direction renders the scroll view's mirrored branch")
@MainActor
func rightToLeftRenders() {
    let pages = makePages(3)
    let binding = Binding(get: { pages[0].id }, set: { _ in })
    renderForCoverage(
        TitledPageView(pages, selection: binding, title: \PagedFixturePage.title) { page in
            Text(page.title)
        }
        .environment(\.layoutDirection, .rightToLeft)
    )
}

// MARK: - TitledPageViewPagedContent direct behavior

@Test("jump updates the selection binding and ignores an out-of-range index")
@MainActor
func jumpUpdatesSelection() {
    var selected = 0
    let content = makePagedContent(makePages(3), selection: Binding(get: { selected }, set: { selected = $0 }))

    content.jump(to: 2)
    #expect(selected == 2)
    content.jump(to: 99)
    #expect(selected == 2)
}

@Test("step moves by pages and stops at the ends")
@MainActor
func stepMovesByPages() {
    var selected = 1
    let content = makePagedContent(makePages(3), selection: Binding(get: { selected }, set: { selected = $0 }))

    content.step(by: 1)
    #expect(selected == 2)
    content.step(by: 1)
    #expect(selected == 2)
    content.step(by: -5)
    #expect(selected == 0)
}

@Test("A selection with no matching page falls back to the page nearest the scroll position")
@MainActor
func unmatchedSelectionFallsBackToPosition() {
    var selected = -1
    let scroll = TitledPageScrollState()
    scroll.pageProgress = 1.2
    let content = makePagedContent(
        makePages(4), selection: Binding(get: { selected }, set: { selected = $0 }), scroll: scroll)
    content.step(by: 1)
    #expect(selected == 2)
    renderForCoverage(makePagedContent(makePages(3), selection: .constant(-1)))
}

@Test("A VoiceOver scroll steps toward the next page")
@MainActor
func stepScrollAdvancesActivePage() {
    var step: Int?
    let scrollView = TitledPageViewPagesScrollView<PagedFixturePage, Int, Text>(
        collection: TitledPageCollection(makePages(3), id: \.id, title: \.title),
        content: { Text($0.title) }, scroll: TitledPageScrollState(), selection: .constant(0),
        onStep: { step = $0 }
    )

    scrollView.stepScroll(edge: .trailing)
    #expect(step == 1)
    scrollView.stepScroll(edge: .leading)
    #expect(step == -1)
}

@Test("Resolved styles preserve color and leading-inset overrides")
@MainActor
func resolvedStylePreservesOverrides() {
    let theme = DefaultTheme()
    let style = TitledPageViewMath.resolveStyle(
        override: PaginationStyle(titleColor: .red, titleLeadingPadding: 24),
        theme: theme
    )
    #expect(style.titleColor == .red)
    #expect(style.titleLeadingPadding == 24)
}

@Test("Prepared pages keep identities and titles synchronized across reordering and replacement")
func preparedPagesFollowModelIdentity() {
    let original = makePages(4)
    let collection = TitledPageCollection([original[3], original[1], original[0]], id: \.id, title: \.title)
    #expect(collection.entries.map(\.id) == [3, 1, 0])
    #expect(collection.header.map(\.id) == [3, 1, 0])
    #expect(collection.titles == ["Page 3", "Page 1", "Page 0"])
    #expect(collection.indices[1] == 1)
    let renamed = TitledPageCollection([PagedFixturePage(id: 1, title: "Changed")], id: \.id, title: \.title)
    #expect(renamed.header[0].id == collection.header[1].id)
    #expect(renamed.titles == ["Changed"])
}

@Test("Production header metrics suppress all peek and gap for none and reduced-motion crossfades")
@MainActor
func productionHeaderPolicy() {
    for direction in PaginationPeekDirection.allCases {
        let style = TitledPageViewMath.resolveStyle(override: .init(peekDirection: direction), theme: DefaultTheme())
        let reduced = TitledPageViewMetrics(viewportWidth: 400, style: style, reduceMotion: true)
        #expect(reduced.slotWidth == 400)
        #expect(reduced.slotStride == 400)
        #expect(reduced.leadingPadding == 0)
        if direction == .none {
            let normal = TitledPageViewMetrics(viewportWidth: 400, style: style, reduceMotion: false)
            #expect(normal.slotWidth == 400)
            #expect(normal.leadingPadding == 0)
        }
    }
}

@Test("Next-title peeking permits backward and forward navigation across the full collection")
@MainActor
func nextTitlePeekDoesNotRestrictNavigation() {
    var selection = 3
    let content = makePagedContent(makePages(4), selection: Binding(get: { selection }, set: { selection = $0 }))
    for target in [0, 1, 2, 3, 1] {
        content.jump(to: target)
        #expect(selection == target)
    }
    renderForCoverage(
        TitledPageView(makePages(4), selection: .constant(2), title: \.title) { Text($0.title) }
            .designPaginationStyle(.init(peekDirection: .unidirectional))
            .designSwipeHint(enabled: false)

    )
}

@Test("The reduced-motion page presentation renders a single stable page")
@MainActor
func crossfadePresentationRenders() {
    let collection = TitledPageCollection(makePages(3), id: \.id, title: \.title)
    renderForCoverage(
        TitledPageCrossfadeContent(
            collection: collection, activeID: collection.entries[1].id,
            content: { Text($0.title) }, onStep: { _ in }
        )
    )
}

@Test("A local swipe-hint toggle preserves inherited timing and distance in either value")
@MainActor
func swipeHintTogglePreservesInheritedPolicy() throws {
    for enabled in [true, false] {
        var observed: TitledPageSwipeHintConfig?
        renderForCoverage(
            SwipeHintEnvironmentProbe { observed = $0 }
                .designSwipeHint(enabled: enabled)
                .designSwipeHint(.init(delay: 2, distance: 75))
        )
        let configuration = try #require(observed)
        #expect(configuration == .init(isEnabled: enabled, delay: 2, distance: 75))
    }
    var observed: TitledPageSwipeHintConfig?
    renderForCoverage(
        SwipeHintEnvironmentProbe { observed = $0 }
            .designSwipeHint(.init(delay: 3, distance: 90))
            .designSwipeHint(enabled: false)
    )
    #expect(observed == .init(delay: 3, distance: 90))
}

private struct SwipeHintEnvironmentProbe: View {
    @Environment(\.designSwipeHintConfig) private var configuration
    let observe: (TitledPageSwipeHintConfig) -> Void
    var body: some View {
        Color.clear.onAppear { observe(configuration) }
    }
}

@MainActor
@Suite("Page model observation and retained crossfades", .serialized)
struct TitledPageLifetimeTests {
    @Test("A constructed pager observes title mutations without being reconstructed")
    func observesPageTitles() async throws {
        let page = ObservableFixturePage()
        var titles: [String] = []
        let pager = TitledPageView(
            [page], selection: .constant(0), title: \.title
        ) { _ in Color.clear }
        .titleContent { context in
            Text(context.currentTitle)
                .onChange(of: context.currentTitle, initial: true) { _, title in titles.append(title) }
        }
        let host = HostedView(pager, size: CGSize(width: 320, height: 240))
        defer { host.close() }
        try await waitUntil { titles.last == "Original" }
        page.title = "Updated"
        try await waitUntil { titles.last == "Updated" }
        #expect(titles == ["Original", "Updated"])
    }

    @Test("Crossfades retain visited page state through navigation and reordering, and defer unvisited content")
    func retainsVisitedState() async throws {
        let model = CrossfadeFixtureModel()
        let host = HostedView(CrossfadeFixtureHost(model: model), size: CGSize(width: 320, height: 240))
        defer { host.close() }
        try await waitUntil { model.identities[0] != nil }
        let original = try #require(model.identities[0])
        #expect(model.identities[1] == nil)
        #expect(model.identities[2] == nil)

        model.selection = 1
        try await waitUntil { model.identities[1] != nil }
        model.pages.reverse()
        model.selection = 0
        model.revision += 1
        try await waitUntil { model.revisions[0] == model.revision }
        #expect(model.identities[0] == original)
        #expect(model.identities[2] == nil)

        model.pages.removeAll { $0.id == 0 }
        try await waitUntil { model.removed.contains(0) }
        model.pages.append(PagedFixturePage(id: 0, title: "Replacement"))
        model.revision += 1
        try await waitUntil { model.revisions[0] == model.revision }
        #expect(model.identities[0] != original)
    }

    @Test("Scroll progress updates a custom footer but never the page content")
    func progressLeavesPagesAlone() async throws {
        let scroll = TitledPageScrollState()
        var pageBuilds = 0
        var observed: [Double] = []
        let content = TitledPageViewPagedContent(
            collection: TitledPageCollection(makePages(3), id: \.id, title: \.title),
            titleAlignment: .automatic, indicatorStyle: .bar,
            customTitle: nil as ((TitledPageViewContext<Int>) -> EmptyView)?,
            customFooter: { context in
                Color.clear.onChange(of: context.progress, initial: true) { _, progress in observed.append(progress) }
            },
            content: { page in
                pageBuilds += 1
                return Text(page.title)
            },
            scroll: scroll, selection: .constant(0)
        )
        let host = HostedView(
            content.designSwipeHint(.disabled).designPaginationStyle(scrollingPagesStyle),
            size: CGSize(width: 320, height: 240))
        defer { host.close() }
        try await waitUntil(refresh: { _ = host.renderPNG() }) {
            scroll.viewportWidth == 320 && observed.last == 0
        }
        #expect(host.waitForStableRender())
        #expect(pageBuilds > 0)

        pageBuilds = 0
        for progress in [0.2, 0.4, 0.6] {
            scroll.pageProgress = progress
            try await waitUntil(refresh: { _ = host.renderPNG() }) { observed.last == progress }
        }
        #expect(pageBuilds == 0)
    }

    @Test(
        "Progress is a whole number on every resting page, with and without insets",
        arguments: [LayoutDirection.leftToRight, .rightToLeft], [0, 24] as [CGFloat]
    )
    func restingProgress(layoutDirection: LayoutDirection, inset: CGFloat) async throws {
        // SwiftUI itself places a middle page off its resting offset in an inset right-to-left
        // scroll view, with or without this component, so check only the ends there.
        let pages = layoutDirection == .rightToLeft && inset > 0 ? [0, 2] : [0, 1, 2]
        for page in pages {
            let scroll = TitledPageScrollState()
            scroll.pageProgress = -1
            let host = HostedView(
                makePagedContent(makePages(3), selection: .constant(page), scroll: scroll)
                    .designSwipeHint(.disabled)
                    .designPaginationStyle(scrollingPagesStyle)
                    .safeAreaPadding(.leading, inset)
                    .safeAreaPadding(.trailing, inset * 2)
                    .environment(\.layoutDirection, layoutDirection),
                size: CGSize(width: 320, height: 240)
            )
            defer { host.close() }
            try await waitUntil(refresh: { _ = host.renderPNG() }) { scroll.pageProgress >= 0 }
            #expect(host.waitForStableRender())
            #expect(abs(scroll.pageProgress - CGFloat(page)) < 0.01, "page \(page): \(scroll.pageProgress)")
        }
    }

    @Test("Many page dots do not widen the pager", arguments: [PaginationIndicatorStyle.dots, .bar])
    func indicatorKeepsPagerWidth(style: PaginationIndicatorStyle) throws {
        var width: CGFloat?
        renderForCoverage(
            TitledPageView(makePages(60), selection: .constant(30), title: \.title) { Text($0.title) }
                .indicatorStyle(style)
                .designSwipeHint(.disabled)
                .onGeometryChange(for: CGFloat.self) {
                    $0.size.width
                } action: {
                    width = $0
                }
        )
        #expect(width == 320)
    }

    @Test("The swipe hint peeks, returns, and re-enables scrolling")
    func swipeHintPlays() async throws {
        // Pagers hosted by tests running in parallel claim the hint in the standard defaults.
        let suiteName = "TitledPageSwipeHintTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let scroll = TitledPageScrollState()
        let content = makePagedContent(makePages(2), selection: .constant(0), scroll: scroll)
        let host = HostedView(
            content.designSwipeHint(.disabled).designPaginationStyle(scrollingPagesStyle),
            size: CGSize(width: 320, height: 240))
        defer { host.close() }
        try await waitUntil { scroll.viewportWidth > 0 }

        await content.playSwipeHintIfNeeded(reduceMotion: false, defaults: defaults)
        #expect(defaults.bool(forKey: TitledPageSwipeHintHistory.storageKey))
        #expect(scroll.isHintPlaying)
        #expect(scroll.hintOffset == -DefaultTheme().spacing.fiveUnits)
        #expect(scroll.progress > 0)

        try await waitUntil { !scroll.isHintPlaying }
        #expect(scroll.hintOffset == 0)
        #expect(scroll.progress == 0)
    }

    @Test("Reduce Motion skips the swipe hint without using it up")
    func swipeHintRespectsReduceMotion() async {
        let scroll = TitledPageScrollState()
        await makePagedContent(makePages(2), selection: .constant(0), scroll: scroll)
            .playSwipeHintIfNeeded(reduceMotion: true)
        #expect(!scroll.isHintPlaying)
        #expect(scroll.hintOffset == 0)
    }
}

@MainActor
@Observable
private final class ObservableFixturePage: Identifiable {
    let id = 0
    var title = "Original"
}

@MainActor
@Observable
private final class CrossfadeFixtureModel {
    var pages = makePages(3)
    var selection = 0
    var revision = 0
    @ObservationIgnored var identities: [Int: UUID] = [:]
    @ObservationIgnored var revisions: [Int: Int] = [:]
    @ObservationIgnored var removed: Set<Int> = []
}

private struct CrossfadeFixtureHost: View {
    let model: CrossfadeFixtureModel

    var body: some View {
        TitledPageCrossfadeContent(
            collection: TitledPageCollection(model.pages, id: \.id, title: \.title),
            activeID: model.selection,
            content: { CrossfadeFixturePage(page: $0, model: model) },
            onStep: { _ in }
        )
    }
}

private struct CrossfadeFixturePage: View {
    let page: PagedFixturePage
    let model: CrossfadeFixtureModel
    @State private var identity = UUID()

    var body: some View {
        Text(page.title)
            .onChange(of: model.revision, initial: true) { _, revision in
                model.identities[page.id] = identity
                model.revisions[page.id] = revision
            }
            .onDisappear { model.removed.insert(page.id) }
    }
}

@Test("None peeking renders only the selected title regardless of neighboring labels")
@MainActor
func noneHeaderDoesNotRenderNeighbors() throws {
    let style = TitledPageViewMath.resolveStyle(override: .init(peekDirection: .none), theme: DefaultTheme())
    let first = TitledPageCollection(
        [PagedFixturePage(id: 0, title: "Current"), PagedFixturePage(id: 1, title: "Neighbor")],
        id: \.id, title: \.title
    )
    let changed = TitledPageCollection(
        [PagedFixturePage(id: 0, title: "Current"), PagedFixturePage(id: 1, title: "Much longer changed neighbor")],
        id: \.id, title: \.title
    )
    let position = TitledPagePosition(scroll: TitledPageScrollState(), activeIndex: 0, isSnapped: false)
    let firstRenderer = ImageRenderer(
        content:
            TitledPageViewHeader(
                resolved: style, entries: first.header, position: position,
                reduceMotion: false, onJump: { _ in }
            )
            .frame(width: 320, height: 60)
    )
    let secondRenderer = ImageRenderer(
        content:
            TitledPageViewHeader(
                resolved: style, entries: changed.header, position: position,
                reduceMotion: false, onJump: { _ in }
            )
            .frame(width: 320, height: 60)
    )
    #if canImport(UIKit)
        let firstImage = try #require(firstRenderer.uiImage?.pngData())
        let secondImage = try #require(secondRenderer.uiImage?.pngData())
    #elseif canImport(AppKit)
        let firstImage = try #require(firstRenderer.nsImage?.tiffRepresentation)
        let secondImage = try #require(secondRenderer.nsImage?.tiffRepresentation)
    #endif
    #expect(firstImage == secondImage)
}
