import DesignSystem
import SwiftUI

/// Internal indicator drawn below the page content of `TitledPageView`.
///
/// Renders one of ``PaginationIndicatorStyle``'s visual treatments and
/// exposes a single AX-adjustable element to assistive technologies.
struct TitledPageViewIndicator: View {

    /// Snapshot of the merged theme + style overrides.
    let resolved: ResolvedPaginationStyle

    /// Indicator style requested by the caller.
    let style: PaginationIndicatorStyle

    /// Number of pages to represent.
    let count: Int

    /// The active page, and the continuous position used by `.bar` to scrub smoothly.
    let position: TitledPagePosition

    /// Display title of the current page, surfaced to VoiceOver.
    let currentTitle: String

    /// Invoked when the user taps a dot to jump to a specific page.
    let onJump: (Int) -> Void

    /// Invoked by the AX-adjustable action with a signed step (+1 / -1).
    let onAdjustableStep: (Int) -> Void

    @Environment(\.designTheme) private var theme

    var body: some View {
        // The reader takes the width it is offered, so an indicator for many pages cannot widen
        // the paged view.
        GeometryReader { proxy in
            switch style {
            case .dots:
                TitledPageViewDotsIndicator(
                    resolved: resolved,
                    count: count,
                    activeIndex: position.activeIndex,
                    availableWidth: proxy.size.width,
                    onJump: onJump
                )
            case .bar:
                TitledPageViewBarIndicator(
                    resolved: resolved,
                    count: count,
                    position: position,
                    availableWidth: proxy.size.width
                )
            case .hidden:
                EmptyView()
            }
        }
        .frame(height: theme.controls.minimumHitTarget)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(Strings.Pagination.indicatorLabel))
        .accessibilityValue(
            Text(Strings.Pagination.pageOfTotal(max(1, position.activeIndex + 1), max(1, count), currentTitle))
        )
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onAdjustableStep(+1)
            case .decrement: onAdjustableStep(-1)
            default: break
            }
        }
    }
}

// MARK: - Dots

/// A row of tappable dots, one per page, used by ``TitledPageViewIndicator``
/// for ``PaginationIndicatorStyle/dots``.
///
/// Dots move closer together as pages are added. Once they no longer fit, the row shows a window
/// of dots around the active page and draws a smaller dot at each end that hides more pages.
private struct TitledPageViewDotsIndicator: View {
    let resolved: ResolvedPaginationStyle
    let count: Int
    let activeIndex: Int
    let availableWidth: CGFloat
    let onJump: (Int) -> Void

    @Environment(\.designTheme) private var theme

    var body: some View {
        let layout = TitledPageDotsLayout(
            count: count,
            activeIndex: activeIndex,
            availableWidth: availableWidth,
            minimumPitch: theme.spacing.threeUnits,
            maximumPitch: theme.controls.minimumHitTarget + theme.spacing.halfUnit
        )
        HStack(spacing: 0) {
            ForEach(layout.pages, id: \.self) { index in
                let diameter = layout.hidesPages(beyond: index) ? theme.spacing.halfUnit : theme.spacing.oneUnit
                Button {
                    onJump(index)
                } label: {
                    Circle()
                        .fill(
                            index == activeIndex
                                ? resolved.indicatorActiveColor
                                : resolved.indicatorInactiveColor
                        )
                        .frame(width: diameter, height: diameter)
                        .frame(width: layout.pitch, height: theme.controls.minimumHitTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Bar

/// A scrubbing progress bar used by ``TitledPageViewIndicator`` for
/// ``PaginationIndicatorStyle/bar``.
private struct TitledPageViewBarIndicator: View {
    let resolved: ResolvedPaginationStyle
    let count: Int
    let position: TitledPagePosition
    let availableWidth: CGFloat

    @Environment(\.designTheme) private var theme

    var body: some View {
        let thumbWidth = min(max(availableWidth / CGFloat(max(1, count)), theme.spacing.threeUnits), availableWidth)
        ZStack(alignment: .leading) {
            Capsule()
                .fill(resolved.indicatorInactiveColor)

            Capsule()
                .fill(resolved.indicatorActiveColor)
                .frame(width: thumbWidth)
                .modifier(
                    TitledPageBarThumbOffset(position: position, count: count, travel: availableWidth - thumbWidth)
                )
        }
        .frame(height: theme.stroke.regular)
        .frame(height: theme.controls.minimumHitTarget)
    }
}

/// Moves the bar's thumb with the scroll position without updating the rest of the indicator.
private struct TitledPageBarThumbOffset: ViewModifier {
    let position: TitledPagePosition
    let count: Int
    let travel: CGFloat

    func body(content: Content) -> some View {
        content.offset(
            x: TitledPageViewMath.barThumbOffset(progress: position.progress, count: count, travel: travel))
    }
}

// MARK: - Previews

private struct TitledPageIndicatorPreview: View {
    let style: PaginationIndicatorStyle
    let count: Int
    @State private var activeIndex = 1
    @State private var scroll = TitledPageScrollState()
    @Environment(\.designTheme) private var theme

    var body: some View {
        TitledPageViewIndicator(
            resolved: TitledPageViewMath.resolveStyle(override: .default, theme: theme),
            style: style,
            count: count,
            position: TitledPagePosition(scroll: scroll, activeIndex: activeIndex, isSnapped: true),
            currentTitle: "Spotlight: Health",
            onJump: { activeIndex = $0 },
            onAdjustableStep: { activeIndex += $0 }
        )
        .padding(theme.spacing.twoUnits)
    }
}

#Preview("Dots") {
    TitledPageIndicatorPreview(style: .dots, count: 4)
}

#Preview("Dots – more pages than fit") {
    TitledPageIndicatorPreview(style: .dots, count: 40)
}

#Preview("Bar") {
    TitledPageIndicatorPreview(style: .bar, count: 4)
}
