import DesignSystem
import OSLog
import SwiftUI

/// Reads the environment's style and hands the picker to a ``SegmentedPickerCore`` that knows the
/// style's concrete type, so everything below is statically typed.
struct SegmentedPickerStyleResolver<SelectionValue: Hashable>: View {
    @Binding var selection: SelectionValue
    let segments: [SegmentedPickerSegment<SelectionValue>]

    @Environment(\.segmentedPickerStyle) private var style

    var body: some View {
        if let style {
            core(style: style)
        } else {
            SegmentedPickerCore(selection: $selection, segments: segments, style: AutomaticSegmentedPickerStyle())
        }
    }

    /// Opens the style existential. Erased because the result type depends on the opened type.
    private func core(style: some ThemeSegmentedPickerStyle) -> AnyView {
        AnyView(SegmentedPickerCore(selection: $selection, segments: segments, style: style))
    }
}

/// A segmented picker with a known style: resolves the selected segment, lets the style draw the
/// control around the segments, and reports content problems.
struct SegmentedPickerCore<SelectionValue: Hashable, Style: ThemeSegmentedPickerStyle>: View {
    @Binding var selection: SelectionValue
    let segments: [SegmentedPickerSegment<SelectionValue>]
    let style: Style

    nonisolated private static var logger: Logger {
        Logger(subsystem: "com.swiftuicomponents", category: "SegmentedPicker")
    }

    var body: some View {
        let selectedIndex = segments.firstIndex { $0.tag == selection }
        SegmentedPickerBodyHost(
            style: style,
            configuration: SegmentedPickerStyleConfiguration(
                content: SegmentedPickerStyleConfiguration.Content(
                    base: AnyView(
                        SegmentedPickerOverflowContainer(
                            selection: $selection,
                            segments: segments,
                            selectedIndex: selectedIndex,
                            style: style
                        )
                    )
                )
            )
        )
        .accessibilityElement(children: .contain)
        .onChange(
            of: SegmentedPickerDiagnostics(
                segmentCount: segments.count,
                untaggedCount: segments.count { $0.tag == nil },
                hasSelectedSegment: selectedIndex != nil
            ),
            initial: true
        ) { _, diagnostics in
            report(diagnostics)
        }
    }

    private func report(_ diagnostics: SegmentedPickerDiagnostics) {
        if diagnostics.segmentCount == 0 {
            Self.logger.fault("SegmentedPicker has no segments; rendering an empty control.")
        }
        if diagnostics.untaggedCount > 0 {
            Self.logger.fault(
                """
                SegmentedPicker has \(diagnostics.untaggedCount, privacy: .public) segment(s) without a tag of \
                its selection type; they cannot be selected.
                """
            )
        }
        // A `nil` selection legitimately matches no segment.
        let mirror = Mirror(reflecting: selection)
        let isNil = mirror.displayStyle == .optional && mirror.children.isEmpty
        if !diagnostics.hasSelectedSegment, diagnostics.segmentCount > 0, !isNil {
            Self.logger.fault("SegmentedPicker selection matches none of its segments' tags; no segment is selected.")
        }
    }
}

/// Chooses between the fitted row and the scrolling row.
struct SegmentedPickerOverflowContainer<SelectionValue: Hashable, Style: ThemeSegmentedPickerStyle>: View {
    @Binding var selection: SelectionValue
    let segments: [SegmentedPickerSegment<SelectionValue>]
    let selectedIndex: Int?
    let style: Style

    @Environment(\.segmentedPickerOverflow) private var overflow

    var body: some View {
        switch overflow {
        case .truncate:
            SegmentedPickerRow(selection: $selection, segments: segments, selectedIndex: selectedIndex, style: style)
        case .scroll:
            // `ViewThatFits` asks the row for its ideal width, which the layout answers with the
            // width its sizing would like, and falls back to scrolling when that is too wide.
            ViewThatFits(in: .horizontal) {
                SegmentedPickerRow(
                    selection: $selection, segments: segments, selectedIndex: selectedIndex, style: style)
                SegmentedPickerScrollingRow(
                    selection: $selection, segments: segments, selectedIndex: selectedIndex, style: style)
            }
        }
    }
}

/// The row inside a horizontal scroll view, for segments that overflow. Scrolls the least
/// distance that brings the selected segment clear of the edge fades; scrolling itself never
/// changes the selection.
struct SegmentedPickerScrollingRow<SelectionValue: Hashable, Style: ThemeSegmentedPickerStyle>: View {
    @Binding var selection: SelectionValue
    let segments: [SegmentedPickerSegment<SelectionValue>]
    let selectedIndex: Int?
    let style: Style

    @Environment(\.designTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let selectedID = selectedIndex.map { segments[$0].id }
        ScrollViewReader { proxy in
            ScrollView(.horizontal) {
                SegmentedPickerRow(
                    selection: $selection, segments: segments, selectedIndex: selectedIndex, style: style
                )
                // A badge or label that changes width can push the selected segment under a fade.
                .onGeometryChange(for: CGFloat.self) { geometry in
                    geometry.size.width
                } action: { _ in
                    guard let selectedID else { return }
                    proxy.scrollTo(SegmentedPickerReveal.Target(segment: selectedID))
                }
            }
            .scrollIndicators(.hidden)
            .scrollEdgeFade(length: SegmentedPickerReveal.margin(in: theme))
            .onChange(of: selectedID) { _, newValue in
                guard let newValue else { return }
                // Under Reduce Motion the row jumps instead of sliding.
                withAnimation(reduceMotion ? nil : theme.motion.selectionAnimation) {
                    proxy.scrollTo(SegmentedPickerReveal.Target(segment: newValue))
                }
            }
            .onAppear {
                guard let selectedID else { return }
                proxy.scrollTo(SegmentedPickerReveal.Target(segment: selectedID))
            }
        }
    }
}

/// How a scrolling picker brings a segment into view.
enum SegmentedPickerReveal {
    /// Identifies the region to reveal for a segment: its frame plus ``margin(in:)`` on each side.
    struct Target: Hashable {
        let segment: Subview.ID
    }

    /// The space kept between a revealed segment and the scroll view's edge. It matches the edge
    /// fade's length so the selected segment is never dimmed by a fade.
    static func margin(in theme: any Theme) -> CGFloat {
        theme.spacing.fourUnits
    }
}

/// The segments and the selection indicator, laid out in one row.
struct SegmentedPickerRow<SelectionValue: Hashable, Style: ThemeSegmentedPickerStyle>: View {
    @Binding var selection: SelectionValue
    let segments: [SegmentedPickerSegment<SelectionValue>]
    let selectedIndex: Int?
    let style: Style

    @FocusState private var focusedSegment: Subview.ID?
    @Environment(\.segmentedPickerSizing) private var sizing
    @Environment(\.designTheme) private var theme
    @Environment(\.controlSize) private var controlSize
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let metrics = SegmentedPickerMetrics(
            control: theme.controls.metrics(for: controlSize), maximumTrackInset: theme.spacing.halfUnit)
        let selectedID = selectedIndex.map { segments[$0].id }
        SegmentedPickerLayout(sizing: sizing, spacing: metrics.trackInset, selectedIndex: selectedIndex) {
            if let selectedID {
                SegmentedPickerIndicatorHost(style: style)
                    .accessibilityHidden(true)
                    .allowsHitTesting(false)
                    // Under Reduce Motion each selection gets its own indicator, so the old one
                    // fades out where it was and the new one fades in, instead of sliding.
                    .id(reduceMotion ? SegmentedPickerIndicatorIdentity.fading(selectedID) : .sliding)
                    .transition(.opacity)
                    .layoutValue(key: SegmentedPickerIndicatorKey.self, value: true)
            }
            ForEach(segments) { segment in
                SegmentedPickerSegmentButton(
                    selection: $selection,
                    segment: segment,
                    isSelected: segment.id == selectedID,
                    style: style,
                    metrics: metrics
                )
                .focused($focusedSegment, equals: segment.id)
            }
        }
        .padding(metrics.trackInset)
        .animation(theme.motion.selectionAnimation(reducingMotion: reduceMotion), value: selectedIndex)
        .onKeyPress(keys: [.leftArrow, .rightArrow]) { press in
            move(isRightArrow: press.key == .rightArrow)
        }
    }

    /// Moves the selection and keyboard focus to the next selectable segment in an arrow key's
    /// direction, starting from the focused segment.
    private func move(isRightArrow: Bool) -> KeyPress.Result {
        let origin = segments.firstIndex { $0.id == focusedSegment } ?? selectedIndex
        let destination = SegmentedPickerMath.keyboardDestination(
            from: origin,
            isSelectable: segments.map(\.isEnabled),
            isForward: SegmentedPickerMath.movesForward(isRightArrow: isRightArrow, layoutDirection: layoutDirection)
        )
        guard let destination, let tag = segments[destination].tag else { return .ignored }
        focusedSegment = segments[destination].id
        if tag != selection {
            selection = tag
        }
        return .handled
    }
}

/// The indicator's identity: one view that slides between segments, or one view per selection
/// that fades in place.
enum SegmentedPickerIndicatorIdentity: Hashable {
    case sliding
    case fading(Subview.ID)
}

/// One segment: a button that selects its tag, with the segment's badge and accessibility state.
struct SegmentedPickerSegmentButton<SelectionValue: Hashable, Style: ThemeSegmentedPickerStyle>: View {
    @Binding var selection: SelectionValue
    let segment: SegmentedPickerSegment<SelectionValue>
    let isSelected: Bool
    let style: Style
    let metrics: SegmentedPickerMetrics

    @Environment(\.designTheme) private var theme
    @Environment(\.locale) private var locale

    var body: some View {
        Button {
            // Tapping the selected segment writes nothing.
            guard let tag = segment.tag, tag != selection else { return }
            selection = tag
        } label: {
            HStack(spacing: theme.spacing.halfUnit) {
                segment.subview
                SegmentBadgeLabel(badge: segment.badge)
            }
            .lineLimit(1)
        }
        .buttonStyle(
            SegmentedPickerSegmentButtonStyle(
                style: style, isSelected: isSelected, isEnabled: segment.isEnabled, metrics: metrics)
        )
        .disabled(!segment.isEnabled)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityValue(segment.badge?.accessibilityValue(locale: locale) ?? Text(verbatim: ""))
        .background {
            Color.clear
                .id(SegmentedPickerReveal.Target(segment: segment.id))
                .padding(.horizontal, -SegmentedPickerReveal.margin(in: theme))
        }
    }
}

/// Lets the picker's style draw a segment's label, then adds the geometry every style shares:
/// the theme's insets, the minimum height, and a touch area that fills the segment.
struct SegmentedPickerSegmentButtonStyle<Style: ThemeSegmentedPickerStyle>: ButtonStyle {
    let style: Style
    let isSelected: Bool
    let isEnabled: Bool
    let metrics: SegmentedPickerMetrics

    @Environment(\.designTheme) private var theme

    func makeBody(configuration: Configuration) -> some View {
        SegmentedPickerSegmentHost(
            style: style,
            configuration: SegmentedPickerSegmentConfiguration(
                label: SegmentedPickerSegmentConfiguration.Label(base: AnyView(configuration.label)),
                isSelected: isSelected,
                isPressed: configuration.isPressed,
                isEnabled: isEnabled
            )
        )
        .padding(.horizontal, metrics.segmentHorizontalInset)
        .padding(.vertical, metrics.segmentVerticalInset)
        // The layout hands each segment its share of the row; the label has to accept it.
        .frame(maxWidth: .infinity, minHeight: metrics.segmentMinHeight, maxHeight: .infinity)
        .contentShape(MinimumHitRegion(shape: Rectangle(), minimum: theme.controls.minimumHitTarget))
    }
}

// MARK: - Style hosts

// A style is a `DynamicProperty`. Each of its three views is made inside its own `View`, so
// SwiftUI installs the style's `@Environment` properties with the values at that position.

struct SegmentedPickerBodyHost<Style: ThemeSegmentedPickerStyle>: View {
    let style: Style
    let configuration: SegmentedPickerStyleConfiguration

    var body: some View {
        style.makeBody(configuration: configuration)
    }
}

struct SegmentedPickerIndicatorHost<Style: ThemeSegmentedPickerStyle>: View {
    let style: Style

    var body: some View {
        style.makeIndicator()
    }
}

struct SegmentedPickerSegmentHost<Style: ThemeSegmentedPickerStyle>: View {
    let style: Style
    let configuration: SegmentedPickerSegmentConfiguration

    var body: some View {
        style.makeSegment(configuration: configuration)
    }
}
