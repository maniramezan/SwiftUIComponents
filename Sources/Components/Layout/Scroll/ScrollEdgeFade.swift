import DesignSystem
import SwiftUI

extension View {
    /// Fades the ends of a scroll view while content is clipped beyond them, to signal that
    /// there is more to scroll to.
    ///
    /// Apply it directly to the `ScrollView`, before any background: the fade is an alpha mask,
    /// so whatever sits behind the scroll view shows through and no matching color is needed.
    /// The view tracks only whether each end overflows, so scrolling between the ends does not
    /// update it.
    ///
    /// - Parameters:
    ///   - axis: The scroll view's axis. Defaults to `.horizontal`.
    ///   - length: How far each fade reaches into the scroll view, in points. `nil` (the default)
    ///     uses `theme.spacing.fourUnits`.
    func scrollEdgeFade(_ axis: Axis = .horizontal, length: CGFloat? = nil) -> some View {
        modifier(ScrollEdgeFade(axis: axis, length: length))
    }
}

/// Tracks a scroll view's clipped ends and masks them.
private struct ScrollEdgeFade: ViewModifier {
    let axis: Axis
    let length: CGFloat?

    /// `nil` until the first layout reports geometry, so the initial fade appears in place
    /// instead of animating in.
    @State private var overflow: ScrollEdgeOverflow?
    @Environment(\.designTheme) private var theme
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: ScrollEdgeOverflow.self) { geometry in
                ScrollLayoutMath.edgeOverflow(in: geometry, axis: axis, layoutDirection: layoutDirection)
            } action: { _, newValue in
                let animation = theme.motion.animation(reducingMotion: reduceMotion)
                withAnimation(overflow == nil ? nil : animation) {
                    overflow = newValue
                }
            }
            .mask {
                ScrollEdgeFadeMask(
                    axis: axis,
                    length: length ?? theme.spacing.fourUnits,
                    overflow: overflow ?? ScrollEdgeOverflow()
                )
                // A scroll view draws its content through the safe area along its axis.
                .ignoresSafeArea(edges: axis == .horizontal ? .horizontal : .vertical)
            }
    }
}

/// The alpha mask: opaque in the middle, with a band at each end that turns into a gradient
/// while that end overflows.
struct ScrollEdgeFadeMask: View {
    let axis: Axis
    let length: CGFloat
    let overflow: ScrollEdgeOverflow

    var body: some View {
        let isHorizontal = axis == .horizontal
        let layout =
            isHorizontal
            ? AnyLayout(HStackLayout(spacing: 0))
            : AnyLayout(VStackLayout(spacing: 0))
        layout {
            ScrollEdgeFadeBand(axis: axis, isStart: true, isFaded: overflow.start)
                .frame(maxWidth: isHorizontal ? length : nil, maxHeight: isHorizontal ? nil : length)
            Color.black
            ScrollEdgeFadeBand(axis: axis, isStart: false, isFaded: overflow.end)
                .frame(maxWidth: isHorizontal ? length : nil, maxHeight: isHorizontal ? nil : length)
        }
        // A mask also clips, so reach past the cross-axis edges to spare shadows and focus rings
        // when the caller disables scroll clipping.
        .padding(isHorizontal ? .vertical : .horizontal, -length)
    }
}

/// One end of a ``ScrollEdgeFadeMask``. SwiftUI mirrors the gradient in right-to-left layouts.
private struct ScrollEdgeFadeBand: View {
    let axis: Axis
    let isStart: Bool
    let isFaded: Bool

    var body: some View {
        let outer: UnitPoint = axis == .horizontal ? (isStart ? .leading : .trailing) : (isStart ? .top : .bottom)
        let inner: UnitPoint = axis == .horizontal ? (isStart ? .trailing : .leading) : (isStart ? .bottom : .top)
        ZStack {
            LinearGradient(colors: [.clear, .black], startPoint: outer, endPoint: inner)
            Color.black
                .opacity(isFaded ? 0 : 1)
        }
    }
}
