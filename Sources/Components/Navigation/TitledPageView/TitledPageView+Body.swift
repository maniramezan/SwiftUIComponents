import DesignSystem
import SwiftUI

// MARK: - Paged content

/// The main paged layout for a ``TitledPageView``: title header → pages → indicator/footer,
/// plus the swipe-hint animation.
///
/// Its body must not read `scroll.progress`, which changes on every frame of a swipe. Views
/// that draw the position read it themselves.
struct TitledPageViewPagedContent<
    Element, ID: Hashable, PageContent: View, TitleContent: View, FooterContent: View
>: View {

    let collection: TitledPageCollection<Element, ID>
    let titleAlignment: TitledPageTitleAlignment
    let indicatorStyle: PaginationIndicatorStyle
    let customTitle: ((TitledPageViewContext<ID>) -> TitleContent)?
    let customFooter: ((TitledPageViewContext<ID>) -> FooterContent)?
    let content: (Element) -> PageContent
    let scroll: TitledPageScrollState

    @Binding var selection: ID

    @Environment(\.designTheme) private var theme
    @Environment(\.designPaginationStyle) private var styleOverride
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.designSwipeHintConfig) private var swipeHintConfig
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        let resolved = TitledPageViewMath.resolveStyle(
            override: styleOverride,
            theme: theme,
            titleAlignment: titleAlignment
        )
        let titles = collection.titles
        let activeIndex = activeIndex
        let crossfades = reduceMotion && resolved.reduceMotionUsesCrossfade
        let position = TitledPagePosition(scroll: scroll, activeIndex: activeIndex, isSnapped: crossfades)

        VStack(spacing: resolved.headerSpacing) {
            if let customTitle {
                TitledPageCustomSlot(
                    position: position, selection: selection, titles: titles, selectPage: jump, content: customTitle)
            } else if resolved.titleAlignment != .hidden {
                TitledPageViewHeader(
                    resolved: resolved,
                    entries: collection.header,
                    position: position,
                    reduceMotion: reduceMotion,
                    onJump: jump
                )
            }

            if crossfades, collection.entries.indices.contains(activeIndex) {
                TitledPageCrossfadeContent(
                    collection: collection, activeID: collection.entries[activeIndex].id, content: content,
                    onStep: step
                )
            } else {
                TitledPageViewPagesScrollView(
                    collection: collection,
                    content: content,
                    scroll: scroll,
                    selection: $selection,
                    onStep: step
                )
            }

            if let customFooter {
                TitledPageCustomSlot(
                    position: position, selection: selection, titles: titles, selectPage: jump, content: customFooter)
            } else if TitledPageViewMath.shouldShowIndicator(count: titles.count, style: indicatorStyle) {
                TitledPageViewIndicator(
                    resolved: resolved,
                    style: indicatorStyle,
                    count: titles.count,
                    position: position,
                    currentTitle: titles.indices.contains(activeIndex) ? titles[activeIndex] : "",
                    onJump: jump,
                    onAdjustableStep: step
                )
            }
        }
        .background {
            if let background = resolved.background {
                Rectangle().fill(background)
            }
        }
        .onGeometryChange(for: CGFloat.self) { geometry in
            geometry.size.width
        } action: { width in
            scroll.viewportWidth = width
        }
        .accessibilityElement(children: .contain)
        .task(
            id: SwipeHintTaskID(
                configuration: swipeHintConfig, reduceMotion: reduceMotion,
                sceneActive: scenePhase == .active, pageCount: collection.entries.count
            )
        ) {
            guard scenePhase == .active else { return }
            await playSwipeHintIfNeeded(reduceMotion: reduceMotion)
        }
    }

    // MARK: - Navigation

    /// The index of the page whose id matches `selection`, or the page nearest the scroll
    /// position when no page does.
    private var activeIndex: Int {
        collection.indices[selection]
            ?? TitledPageViewMath.stepIndex(
                by: 0, from: Int(scroll.pageProgress.rounded()), count: collection.entries.count)
    }

    /// Not `private` so tests can drive it directly rather than simulating a
    /// real tap on the header title, an indicator dot, or an accessibility
    /// adjustable action.
    func jump(to index: Int) {
        guard collection.entries.indices.contains(index) else { return }
        withAnimation(theme.motion.animation(reducingMotion: reduceMotion)) {
            selection = collection.entries[index].id
        }
    }

    func step(by delta: Int) {
        jump(to: TitledPageViewMath.stepIndex(by: delta, from: activeIndex, count: collection.entries.count))
    }

    // MARK: - Swipe hint

    /// Plays a brief peek animation that reveals the leading edge of the next page,
    /// then springs back. Fires once per installation when hints are enabled, there are
    /// 2+ pages, the user is still on page 0, and Reduce Motion is off.
    ///
    /// Each half starts when the animation before it completes, so a theme's
    /// `motion.selectionAnimation` sets the pace of the whole hint.
    func playSwipeHintIfNeeded(reduceMotion: Bool, defaults: UserDefaults = .standard) async {
        guard swipeHintConfig.isEnabled, collection.entries.count > 1, !reduceMotion else { return }
        do {
            try await Task.sleep(for: .seconds(swipeHintConfig.delay))
        } catch {
            return
        }
        guard activeIndex == 0, TitledPageSwipeHintHistory.claim(in: defaults) else { return }

        let animation = theme.motion.selectionAnimation
        scroll.isHintPlaying = true
        withAnimation(animation) {
            // Shifting content left reveals the next page in both LTR (next is right)
            // and RTL (next is left in physical layout), and keeps the progress positive.
            scroll.hintOffset = -(swipeHintConfig.distance ?? theme.spacing.fiveUnits)
        } completion: {
            withAnimation(animation) {
                scroll.hintOffset = 0
            } completion: {
                scroll.isHintPlaying = false
            }
        }
    }
}

private struct SwipeHintTaskID: Equatable {
    let configuration: TitledPageSwipeHintConfig
    let reduceMotion: Bool
    let sceneActive: Bool
    let pageCount: Int
}

// MARK: - Position

/// Where a ``TitledPageView`` is: the selected page, and the continuous position to draw.
@MainActor
struct TitledPagePosition {
    let scroll: TitledPageScrollState
    let activeIndex: Int
    /// Whether the position jumps from page to page, as it does while pages cross-fade.
    let isSnapped: Bool

    /// The continuous position. Reading it in a view's body updates that view on every frame of
    /// a swipe, so read it only in the smallest view that draws it.
    var progress: CGFloat { isSnapped ? CGFloat(activeIndex) : scroll.progress }
}

// MARK: - Custom title and footer

/// Runs a caller's title or footer builder with the current page state.
struct TitledPageCustomSlot<ID: Hashable, Content: View>: View {
    let position: TitledPagePosition
    let selection: ID
    let titles: [String]
    let selectPage: (Int) -> Void
    let content: (TitledPageViewContext<ID>) -> Content

    var body: some View {
        let index = position.activeIndex
        content(
            TitledPageViewContext(
                selection: selection,
                activeIndex: index,
                progress: Double(position.progress),
                pageCount: titles.count,
                titles: titles,
                currentTitle: titles.indices.contains(index) ? titles[index] : "",
                previousTitle: titles.indices.contains(index - 1) ? titles[index - 1] : nil,
                nextTitle: titles.indices.contains(index + 1) ? titles[index + 1] : nil,
                selectPage: selectPage
            )
        )
    }
}

// MARK: - Pages scroll view

/// The horizontally-paging `ScrollView` of page content.
struct TitledPageViewPagesScrollView<Element, ID: Hashable, PageContent: View>: View {

    let collection: TitledPageCollection<Element, ID>
    let content: (Element) -> PageContent
    let scroll: TitledPageScrollState

    @Binding var selection: ID

    let onStep: (Int) -> Void

    @Environment(\.layoutDirection) private var layoutDirection

    /// Bridges the `ID?` shape required by `scrollPosition(id:)` to the
    /// non-optional `Binding<ID>` API. Updates must name an existing page.
    private var scrollPositionBinding: Binding<ID?> {
        Binding(
            get: { selection },
            set: { value in
                guard let value, collection.indices[value] != nil else { return }
                selection = value
            })
    }

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: 0) {
                ForEach(collection.entries) { page in
                    content(page.element)
                        .containerRelativeFrame(.horizontal)
                        .id(page.id)
                        .accessibilityElement(children: .contain)
                        .accessibilityLabel(Text(page.title))
                }
            }
            .modifier(TitledPageHintOffset(scroll: scroll))
            .scrollTargetLayout()
        }
        .scrollIndicators(.hidden)
        .scrollTargetBehavior(.paging)
        .scrollDisabled(scroll.isHintPlaying)
        .scrollPosition(id: scrollPositionBinding)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            TitledPageViewMath.progress(in: geometry, layoutDirection: layoutDirection)
        } action: { _, progress in
            scroll.pageProgress = progress
        }
        .accessibilityScrollAction { edge in
            stepScroll(edge: edge)
        }
    }

    /// Advances (or retreats) the active page in response to a VoiceOver
    /// scroll gesture.
    ///
    /// Not `private` so tests can drive it directly rather than simulating a
    /// real VoiceOver accessibility scroll gesture.
    func stepScroll(edge: Edge) {
        onStep(ScrollLayoutMath.accessibilityStep(for: edge, layoutDirection: layoutDirection))
    }
}

/// Shifts the pages while the swipe hint plays, without updating the pages themselves.
private struct TitledPageHintOffset: ViewModifier {
    let scroll: TitledPageScrollState

    func body(content: Content) -> some View {
        content.offset(x: scroll.hintOffset)
    }
}

// MARK: - Crossfading pages

struct TitledPageCrossfadeContent<Element, ID: Hashable, PageContent: View>: View {
    let collection: TitledPageCollection<Element, ID>
    let activeID: ID
    let content: (Element) -> PageContent
    let onStep: (Int) -> Void
    @Environment(\.designTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        ZStack {
            ForEach(collection.entries) { entry in
                TitledPageCrossfadePage(entry: entry, isActive: entry.id == activeID, content: content)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(theme.motion.animation(reducingMotion: true), value: activeID)
        .gesture(
            DragGesture().onEnded { value in
                guard abs(value.translation.width) > theme.controls.minimumHitTarget else { return }
                let physicalStep = value.translation.width < 0 ? 1 : -1
                onStep(layoutDirection == .rightToLeft ? -physicalStep : physicalStep)
            }
        )
        .accessibilityScrollAction { edge in
            onStep(ScrollLayoutMath.accessibilityStep(for: edge, layoutDirection: layoutDirection))
        }
    }
}

private struct TitledPageCrossfadePage<Element, ID: Hashable, PageContent: View>: View {
    let entry: TitledPageCollection<Element, ID>.Entry
    let isActive: Bool
    let content: (Element) -> PageContent
    @State private var hasBeenActive = false

    var body: some View {
        Group {
            if isActive || hasBeenActive {
                content(entry.element)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(Text(entry.title))
            }
        }
        .opacity(isActive ? 1 : 0)
        .allowsHitTesting(isActive)
        .accessibilityHidden(!isActive)
        .onChange(of: isActive, initial: true) { _, active in
            if active && !hasBeenActive { hasBeenActive = true }
        }
    }
}
