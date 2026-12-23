import DesignSystem
import SwiftUI

/// The default title strip of a ``TitledPageView``.
struct TitledPageViewHeader<ID: Hashable>: View {
    let resolved: ResolvedPaginationStyle
    let entries: [TitledPageTitle<ID>]
    let position: TitledPagePosition
    let reduceMotion: Bool
    let onJump: (Int) -> Void
    @Environment(\.designTheme) private var theme

    var body: some View {
        let viewportWidth = position.scroll.viewportWidth
        let activeIndex = position.activeIndex
        Group {
            if entries.count == 1 || position.isSnapped || resolved.peekDirection == .none {
                ZStack {
                    if entries.indices.contains(activeIndex) {
                        Text(entries[activeIndex].title)
                            .id(entries[activeIndex].id)
                            .transition(.opacity)
                            .font(resolved.titleFont)
                            .foregroundStyle(resolved.titleColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                }
                .frame(maxWidth: .infinity, alignment: restingAlignment)
                .animation(theme.motion.animation(reducingMotion: reduceMotion), value: activeIndex)
            } else {
                let metrics = TitledPageViewMetrics(
                    viewportWidth: viewportWidth, style: resolved, reduceMotion: reduceMotion)
                HStack(spacing: resolved.titleGap) {
                    ForEach(entries) { entry in
                        Button {
                            onJump(entry.index)
                        } label: {
                            Text(entry.title)
                                .font(resolved.titleFont)
                                .foregroundStyle(
                                    entry.index == activeIndex ? resolved.titleColor : resolved.adjacentTitleColor
                                )
                                .opacity(entry.index == activeIndex ? 1 : 0.6)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .frame(width: metrics.slotWidth, alignment: slotAlignment)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.leading, resolved.titleLeadingPadding ?? metrics.leadingPadding)
                .modifier(TitledPageTitleOffset(position: position, stride: metrics.slotStride))
                .frame(width: viewportWidth, alignment: .leading)
                .clipped()
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    private var slotAlignment: Alignment {
        switch TitledPageViewMath.titleLayout(for: resolved.titleAlignment, fallbackDirection: resolved.peekDirection) {
        case .trailing: .trailing
        case .center: .center
        default: .leading
        }
    }

    /// Alignment of a title that has no neighbors to slide between.
    private var restingAlignment: Alignment {
        TitledPageViewMath.restingTitleAlignment(for: resolved.titleAlignment, pageCount: entries.count)
    }
}

/// Slides the titles with the scroll position. Reading the position here, not in the strip's
/// body, keeps a swipe from rebuilding every title on every frame.
private struct TitledPageTitleOffset: ViewModifier {
    let position: TitledPagePosition
    let stride: CGFloat

    func body(content: Content) -> some View {
        content.offset(x: TitledPageViewMath.headerOffset(progress: position.progress, stride: stride))
    }
}

// MARK: - Previews

/// A title strip at a fixed scroll position.
private struct TitledPageHeaderPreview: View {
    let style: PaginationStyle
    let progress: CGFloat
    @State private var scroll = TitledPageScrollState()
    @Environment(\.designTheme) private var theme

    var body: some View {
        TitledPageViewHeader(
            resolved: TitledPageViewMath.resolveStyle(override: style, theme: theme),
            entries: TitledPageCollection(
                ["Best of 2025", "Spotlight: Health", "Travel Companions"], id: \.self, title: \.self
            ).header,
            position: TitledPagePosition(scroll: scroll, activeIndex: Int(progress.rounded()), isSnapped: false),
            reduceMotion: false,
            onJump: { _ in }
        )
        .onGeometryChange(for: CGFloat.self) {
            $0.size.width
        } action: {
            scroll.viewportWidth = $0
        }
        .onChange(of: progress, initial: true) { scroll.pageProgress = progress }
        .padding(.vertical, theme.spacing.twoUnits)
    }
}

#Preview("Snapped to first page") {
    TitledPageHeaderPreview(style: .default, progress: 0)
}

#Preview("Mid-swipe between pages 1 and 2") {
    TitledPageHeaderPreview(style: .default, progress: 1.4)
}

#Preview("Center alignment – snapped to page 1") {
    TitledPageHeaderPreview(style: .init(titleAlignment: .center), progress: 1)
}

#Preview("Unidirectional – dimmed previous title") {
    TitledPageHeaderPreview(style: .init(peekDirection: .unidirectional, titleAlignment: .leading), progress: 1)
}
