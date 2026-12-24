import DesignSystem
import SwiftUI
import Testing

@testable import Components

#if canImport(AppKit)
    import AppKit
    import TestCommonsUI
#endif

// MARK: - Sizing math

@Suite("Segmented picker widths")
struct SegmentedPickerWidthTests {
    private func widths(
        _ ideal: [CGFloat], available: CGFloat?, sizing: SegmentedPickerSizing, spacing: CGFloat = 10
    ) -> [CGFloat] {
        SegmentedPickerMath.widths(idealWidths: ideal, availableWidth: available, spacing: spacing, sizing: sizing)
    }

    @Test("Without a width to fill, each sizing reports the widths it would like", arguments: [nil, CGFloat.infinity])
    func preferredWidths(available: CGFloat?) {
        #expect(widths([40, 80, 60], available: available, sizing: .intrinsic) == [40, 80, 60])
        #expect(widths([40, 80, 60], available: available, sizing: .proportional) == [40, 80, 60])
        #expect(widths([40, 80, 60], available: available, sizing: .equal) == [80, 80, 80])
    }

    @Test("Equal sizing needs the widest segment once per segment, not the sum of the labels")
    func equalSizingFitsOnWidestTimesCount() {
        let preferred = widths([40, 80, 60], available: nil, sizing: .equal)
        let intrinsic = widths([40, 80, 60], available: nil, sizing: .intrinsic)

        #expect(SegmentedPickerMath.totalWidth(preferred, spacing: 10) == 260)
        #expect(SegmentedPickerMath.totalWidth(intrinsic, spacing: 10) == 200)
    }

    @Test("Intrinsic sizing keeps ideal widths while they fit")
    func intrinsicKeepsIdealWidths() {
        #expect(widths([40, 80], available: 500, sizing: .intrinsic) == [40, 80])
        #expect(widths([40, 80], available: 130, sizing: .intrinsic) == [40, 80])
    }

    @Test(
        "A width that is too narrow shrinks every sizing to fit it exactly",
        arguments: SegmentedPickerSizing.allCases
    )
    func narrowWidthShrinks(sizing: SegmentedPickerSizing) {
        let result = widths([40, 80], available: 70, sizing: sizing)

        #expect(SegmentedPickerMath.totalWidth(result, spacing: 10) == 70)
        #expect(result == (sizing == .equal ? [30, 30] : [20, 40]))
    }

    @Test("Equal and proportional sizing fill a wider width")
    func fillingSizingsGrow() {
        #expect(widths([40, 80], available: 250, sizing: .equal) == [120, 120])
        #expect(widths([40, 80], available: 250, sizing: .proportional) == [80, 160])
    }

    @Test("Empty, zero-width and gap-only input stays finite", arguments: SegmentedPickerSizing.allCases)
    func degenerateInput(sizing: SegmentedPickerSizing) {
        #expect(widths([], available: 200, sizing: sizing).isEmpty)
        #expect(widths([0, 0], available: 200, sizing: sizing) == [0, 0])
        #expect(widths([40, 80], available: 4, sizing: sizing) == [0, 0])
        #expect(SegmentedPickerMath.totalWidth([], spacing: 10) == 0)
    }
}

@Suite("Segmented picker metrics")
struct SegmentedPickerMetricsTests {
    @Test("The track inset counts toward the control's height", arguments: ControlSize.allCases)
    func heightAddsUp(controlSize: ControlSize) {
        let control = DefaultControls().metrics(for: controlSize)
        let metrics = SegmentedPickerMetrics(control: control, maximumTrackInset: 4)

        #expect(metrics.segmentMinHeight + 2 * metrics.trackInset == control.height)
        #expect(metrics.segmentVerticalInset + metrics.trackInset == control.verticalInset)
        #expect(metrics.segmentHorizontalInset == control.horizontalInset)
        #expect(metrics.trackInset <= 4)
    }

    @Test("Degenerate control metrics never produce negative dimensions")
    func clampsToZero() {
        let metrics = SegmentedPickerMetrics(
            control: ControlMetrics(height: 2, horizontalInset: 0, verticalInset: -3), maximumTrackInset: 4)

        #expect(metrics.trackInset == 0)
        #expect(metrics.segmentVerticalInset == 0)
        #expect(metrics.segmentMinHeight == 2)
    }
}

// MARK: - Keyboard

@Suite("Segmented picker keyboard movement")
struct SegmentedPickerKeyboardTests {
    @Test(
        "Arrows move to the next selectable segment and stop at the ends",
        arguments: [
            (Optional(0), true, Optional(1)),
            (Optional(1), true, Optional(3)),
            (Optional(3), true, nil),
            (Optional(3), false, Optional(1)),
            (Optional(1), false, Optional(0)),
            (Optional(0), false, nil),
            (nil, true, Optional(0)),
            (nil, false, Optional(3)),
        ] as [(Int?, Bool, Int?)]
    )
    func destination(from index: Int?, isForward: Bool, expected: Int?) {
        let destination = SegmentedPickerMath.keyboardDestination(
            from: index, isSelectable: [true, true, false, true], isForward: isForward)
        #expect(destination == expected)
    }

    @Test("Nothing selectable means nowhere to move", arguments: [true, false])
    func nothingSelectable(isForward: Bool) {
        #expect(SegmentedPickerMath.keyboardDestination(from: nil, isSelectable: [], isForward: isForward) == nil)
        #expect(
            SegmentedPickerMath.keyboardDestination(from: 0, isSelectable: [false, false], isForward: isForward) == nil
        )
    }

    @Test("An arrow moves the selection the way it points in both layout directions")
    func arrowDirection() {
        #expect(SegmentedPickerMath.movesForward(isRightArrow: true, layoutDirection: .leftToRight))
        #expect(!SegmentedPickerMath.movesForward(isRightArrow: false, layoutDirection: .leftToRight))
        #expect(!SegmentedPickerMath.movesForward(isRightArrow: true, layoutDirection: .rightToLeft))
        #expect(SegmentedPickerMath.movesForward(isRightArrow: false, layoutDirection: .rightToLeft))
    }
}

// MARK: - Badges

@Suite("Segment badges")
struct SegmentBadgeTests {
    private let locale = Locale(identifier: "en_US")

    @Test("Counts above 99 are drawn capped and spoken in full")
    func countIsCapped() {
        #expect(SegmentBadge.count(7).presentation(locale: locale) == .label("7"))
        #expect(SegmentBadge.count(99).presentation(locale: locale) == .label("99"))
        #expect(SegmentBadge.count(100).presentation(locale: locale) == .label("99+"))
        #expect(SegmentBadge.count(1280).presentation(locale: locale) == .label("99+"))
        #expect(SegmentBadge.count(1280).spokenValue(locale: locale) == "1,280")
    }

    @Test("Counts use the locale's digits")
    func countIsLocalized() {
        let arabic = Locale(identifier: "ar_EG")
        #expect(SegmentBadge.count(5).presentation(locale: arabic) == .label("٥"))
        #expect(SegmentBadge.count(500).presentation(locale: arabic) == .label("٩٩+"))
    }

    @Test("Empty badges show and speak nothing", arguments: [SegmentBadge.count(0), .count(-4), .text("")])
    func emptyBadges(badge: SegmentBadge) {
        #expect(badge.presentation(locale: locale) == nil)
        #expect(badge.spokenValue(locale: locale) == nil)
    }

    @Test("Text is drawn and spoken verbatim, and a dot has a localized description")
    func textAndDot() {
        #expect(SegmentBadge.text("Beta").presentation(locale: locale) == .label("Beta"))
        #expect(SegmentBadge.text("Beta").spokenValue(locale: locale) == "Beta")
        #expect(SegmentBadge.dot.presentation(locale: locale) == .dot)
        #expect(SegmentBadge.dot.spokenValue(locale: locale) == nil)
    }

    @Test("The dot's spoken description resolves in the package bundle")
    func dotDescription() {
        #expect(String(localized: Strings.SegmentedPicker.dotBadge) == "New")
    }
}

// MARK: - Rendering

@MainActor
@Suite("Segmented picker rendering")
struct SegmentedPickerRenderingTests {
    @Test("Badges, disabled segments, an empty picker and a disabled picker render")
    func variantsRender() {
        for sizing in SegmentedPickerSizing.allCases {
            for overflow in SegmentedPickerOverflow.allCases {
                renderForCoverage(
                    VStack {
                        SegmentedPicker(selection: .constant("b")) {
                            Text("First").tag("a").segmentBadge(.dot)
                            Text("Second").tag("b").segmentBadge(.count(128))
                            Label("Third", systemImage: "star").tag("c").segmentBadge(.text("Beta"))
                            Text("Fourth").tag("d").segmentDisabled()
                            Text("Untagged")
                        }
                        SegmentedPicker(selection: .constant("a")) {}
                        SegmentedPicker(selection: .constant(3)) {
                            ForEach(0..<20, id: \.self) { Text("Segment \($0)").tag($0) }
                        }
                        .segmentedPickerStyle(.prominent)
                        .disabled(true)
                    }
                    .segmentedPickerSizing(sizing)
                    .segmentedPickerOverflow(overflow)
                )
            }
        }
    }
}

// MARK: - Hosted behavior

#if canImport(AppKit)
    /// What a hosted picker reported while rendering.
    @MainActor
    private final class PickerProbe {
        /// Indicator views still on screen, oldest first. A replaced indicator stays until its
        /// fade ends, and can report again after its successor.
        var indicators: [(id: UUID, frame: CGRect)] = []
        var indicator: CGRect? { indicators.last?.frame }
        var labels: [Int: CGRect] = [:]
        var body: CGRect?
        var renderedStyles: Set<String> = []
        var writes: [Int?] = []
    }

    /// A style with no decoration that reports the frames it is given, in window coordinates.
    private struct ProbeStyle: ThemeSegmentedPickerStyle {
        let name: String
        let probe: PickerProbe

        func makeBody(configuration: Configuration) -> some View {
            configuration.content
                .onGeometryChange(for: CGRect.self) {
                    $0.frame(in: .global)
                } action: {
                    probe.body = $0
                }
        }

        func makeIndicator() -> some View {
            ProbeIndicator(probe: probe)
        }

        func makeSegment(configuration: SegmentConfiguration) -> some View {
            let _ = probe.renderedStyles.insert(name)
            configuration.label
        }
    }

    private struct ProbeIndicator: View {
        let probe: PickerProbe
        @State private var id = UUID()

        var body: some View {
            Color.red
                .onGeometryChange(for: CGRect.self) {
                    $0.frame(in: .global)
                } action: {
                    if let index = probe.indicators.firstIndex(where: { $0.id == id }) {
                        probe.indicators[index].frame = $0
                    } else {
                        probe.indicators.append((id, $0))
                    }
                }
                .onDisappear { probe.indicators.removeAll { $0.id == id } }
        }
    }

    /// A style that changes one part of a built-in style by forwarding the rest to it.
    private struct ForwardingStyle: ThemeSegmentedPickerStyle {
        let probe: PickerProbe
        private let base = ProminentSegmentedPickerStyle()

        func makeBody(configuration: Configuration) -> some View {
            base.makeBody(configuration: configuration)
        }

        func makeIndicator() -> some View {
            ProbeStyle(name: "forwarding", probe: probe).makeIndicator()
        }

        func makeSegment(configuration: SegmentConfiguration) -> some View {
            base.makeSegment(configuration: configuration)
        }
    }

    /// Fixed-width labels, so every expected frame can be worked out by hand.
    private struct ProbeSegments: View {
        let widths: [CGFloat]
        let probe: PickerProbe
        var disabled: Set<Int> = []

        var body: some View {
            ForEach(Array(widths.enumerated()), id: \.offset) { index, width in
                Color.blue.frame(width: width, height: 10)
                    .onGeometryChange(for: CGRect.self) {
                        $0.frame(in: .global)
                    } action: {
                        probe.labels[index] = $0
                    }
                    .tag(index)
                    .segmentDisabled(disabled.contains(index))
            }
        }
    }

    @MainActor
    @Suite("Segmented picker hosting", .serialized)
    struct SegmentedPickerHostingTests {
        private static let size = CGSize(width: 400, height: 120)
        /// Regular control size with the default theme: 44 tall, 16 of horizontal inset, 4 of track inset.
        private static let inset: CGFloat = 16
        private static let track: CGFloat = 4

        /// Hosts a picker pinned to the top leading corner of a 400-point-wide window.
        private func host(_ picker: some View, layoutDirection: LayoutDirection = .leftToRight) -> HostedView<some View>
        {
            let hosted = HostedView(
                picker
                    .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
                    .environment(\.layoutDirection, layoutDirection),
                size: Self.size
            )
            _ = hosted.waitForStableRender()
            return hosted
        }

        private func binding(_ value: Int, probe: PickerProbe) -> Binding<Int> {
            var stored = value
            return Binding(
                get: { stored },
                set: {
                    stored = $0
                    probe.writes.append($0)
                })
        }

        // MARK: Frames

        @Test("Intrinsic sizing hugs the labels and puts the indicator behind the selection")
        func intrinsicFrames() throws {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(1)) { ProbeSegments(widths: [30, 50, 40], probe: probe) }
                    .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
            )
            defer { hosted.close() }

            let first = Self.track
            let second = first + 30 + 2 * Self.inset + Self.track
            #expect(probe.body == CGRect(x: 0, y: 0, width: 232, height: 44))
            #expect(probe.indicator == CGRect(x: second, y: Self.track, width: 50 + 2 * Self.inset, height: 36))
            #expect(probe.labels[0]?.minX == first + Self.inset)
            #expect(probe.labels[1]?.midY == 22)
        }

        @Test("Equal and proportional sizing fill the width", arguments: [0, 1, 2])
        func fillingFrames(selected: Int) throws {
            let equal = PickerProbe()
            let proportional = PickerProbe()
            let hosted = host(
                VStack(spacing: 0) {
                    SegmentedPicker(selection: .constant(selected)) {
                        ProbeSegments(widths: [30, 50, 40], probe: equal)
                    }
                    .segmentedPickerSizing(.equal)
                    .segmentedPickerStyle(ProbeStyle(name: "equal", probe: equal))
                    SegmentedPicker(selection: .constant(selected)) {
                        ProbeSegments(widths: [30, 50, 40], probe: proportional)
                    }
                    .segmentedPickerSizing(.proportional)
                    .segmentedPickerStyle(ProbeStyle(name: "proportional", probe: proportional))
                }
            )
            defer { hosted.close() }

            // 400 wide, less 8 of track inset and 8 of gaps, leaves 384 to share.
            let equalFrame = try #require(equal.indicator)
            #expect(equal.body?.width == 400)
            #expect(equalFrame.width == 128)
            #expect(equalFrame.minX == Self.track + CGFloat(selected) * 132)

            // Ideal widths are 62, 82 and 72, so each point of ideal width gets 384 / 216.
            let ideals: [CGFloat] = [62, 82, 72]
            let proportionalFrame = try #require(proportional.indicator)
            #expect(proportional.body?.width == 400)
            #expect(abs(proportionalFrame.width - ideals[selected] * 384 / 216) < 0.01)
        }

        @Test("Right-to-left layout mirrors the segments")
        func rightToLeftFrames() throws {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(0)) { ProbeSegments(widths: [30, 50, 40], probe: probe) }
                    .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe)),
                layoutDirection: .rightToLeft
            )
            defer { hosted.close() }

            let indicator = try #require(probe.indicator)
            #expect(indicator.maxX == Self.size.width - Self.track)
            #expect(indicator.width == 30 + 2 * Self.inset)
            #expect(try #require(probe.labels[1]).maxX < indicator.minX)
        }

        @Test("The control is as tall as the theme's control size", arguments: ControlSize.allCases)
        func heightFollowsControlSize(controlSize: ControlSize) {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(0)) { ProbeSegments(widths: [30, 50], probe: probe) }
                    .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
                    .controlSize(controlSize)
            )
            defer { hosted.close() }

            #expect(probe.body?.height == DefaultControls().metrics(for: controlSize).height)
        }

        @Test(
            "Built-in styles with text labels keep the theme's height",
            arguments: ControlSize.allCases)
        func textHeightFollowsControlSize(controlSize: ControlSize) {
            let picker = SegmentedPicker(selection: .constant(0)) {
                Text("One").tag(0)
                Text("Two").tag(1).segmentBadge(.count(3))
            }
            .controlSize(controlSize)
            let expected = DefaultControls().metrics(for: controlSize).height

            for view in [AnyView(picker), AnyView(picker.segmentedPickerStyle(.prominent))] {
                let height = NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: 400, height: 400))
                    .height
                #expect(height == expected)
            }
        }

        // MARK: Selection

        @Test("A selection that matches no tag draws no indicator")
        func missingSelection() {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(99)) { ProbeSegments(widths: [30, 50, 40], probe: probe) }
                    .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
            )
            defer { hosted.close() }

            #expect(probe.indicator == nil)
            #expect(probe.labels.count == 3)
        }

        @Test("An optional selection is empty when nil and matches plain tags")
        func optionalSelection() throws {
            let empty = PickerProbe()
            let selected = PickerProbe()
            let hosted = host(
                VStack(spacing: 0) {
                    SegmentedPicker(selection: .constant(Int?.none)) { ProbeSegments(widths: [30, 50], probe: empty) }
                        .segmentedPickerStyle(ProbeStyle(name: "empty", probe: empty))
                    SegmentedPicker(selection: .constant(Int?.some(1))) {
                        ProbeSegments(widths: [30, 50], probe: selected)
                    }
                    .segmentedPickerStyle(ProbeStyle(name: "selected", probe: selected))
                }
            )
            defer { hosted.close() }

            #expect(empty.indicator == nil)
            #expect(try #require(selected.indicator).width == 50 + 2 * Self.inset)
        }

        @Test("A ForEach tags its segments with their identity")
        func implicitTags() throws {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant("b")) {
                    ForEach(["a", "b", "c"], id: \.self) { _ in Color.blue.frame(width: 30, height: 10) }
                }
                .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
            )
            defer { hosted.close() }

            #expect(try #require(probe.indicator).minX == Self.track + 30 + 2 * Self.inset + Self.track)
        }

        @Test("Clicking writes the tag once; the selected, disabled and untagged segments write nothing")
        func clicks() throws {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: binding(0, probe: probe)) {
                    ProbeSegments(widths: [30, 50, 40], probe: probe, disabled: [2])
                    Color.blue.frame(width: 60, height: 10)
                }
                .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
            )
            defer { hosted.close() }

            // Segment cells start at 4, 70, 156 and 232.
            try clickRow(atX: 20, in: hosted.window)
            #expect(probe.writes.isEmpty)
            try clickRow(atX: 180, in: hosted.window)
            try clickRow(atX: 280, in: hosted.window)
            #expect(probe.writes.isEmpty)
            try clickRow(atX: 100, in: hosted.window)
            #expect(probe.writes == [1])
            try clickRow(atX: 100, in: hosted.window)
            #expect(probe.writes == [1])
        }

        // MARK: Overflow

        @Test("Equal sizing scrolls once the widest segment no longer fits once per segment")
        func equalSizingOverflowDecision() throws {
            // Ideal widths are 62, 232 and 62: 356 in total, which fits in 400, but equal sizing
            // needs 3 × 232. Truncating instead would squeeze the wide label to 128.
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(1)) { ProbeSegments(widths: [30, 200, 30], probe: probe) }
                    .segmentedPickerSizing(.equal)
                    .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
            )
            defer { hosted.close() }

            #expect(try #require(probe.indicator).width == 232)
            #expect(probe.body?.width == 400)
        }

        @Test("Truncating shrinks the segments to the width instead of scrolling")
        func truncatingOverflow() throws {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(1)) { ProbeSegments(widths: [30, 200, 30], probe: probe) }
                    .segmentedPickerSizing(.equal)
                    .segmentedPickerOverflow(.truncate)
                    .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
            )
            defer { hosted.close() }

            #expect(try #require(probe.indicator).width == 128)
            #expect(probe.body?.width == 400)
        }

        @Test(
            "A scrolling picker reveals its selection clear of the edge fades",
            arguments: [LayoutDirection.leftToRight, .rightToLeft], [0, 7, 19]
        )
        func revealsInitialSelection(layoutDirection: LayoutDirection, selected: Int) throws {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(selected)) {
                    ProbeSegments(widths: Array(repeating: 60, count: 20), probe: probe)
                }
                .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe)),
                layoutDirection: layoutDirection
            )
            defer { hosted.close() }

            let indicator = try #require(probe.indicator)
            let margin = DefaultTheme().spacing.fourUnits
            // The first and last segments rest against their end, where there is no fade.
            let leadingLimit = selected == 0 ? Self.track : margin
            let trailingLimit = selected == 19 ? Self.track : margin
            let isLeftToRight = layoutDirection == .leftToRight
            #expect(indicator.minX >= (isLeftToRight ? leadingLimit : trailingLimit) - 0.5)
            #expect(indicator.maxX <= Self.size.width - (isLeftToRight ? trailingLimit : leadingLimit) + 0.5)
        }

        @Test("Changing the selection scrolls the least distance that reveals it")
        func revealsChangedSelection() throws {
            let probe = PickerProbe()
            let state = SelectionBox()
            let hosted = host(SelectionHarness(state: state, probe: probe))
            defer { hosted.close() }
            let margin = DefaultTheme().spacing.fourUnits

            // Segment cells are 92 wide with 4 between them; the fifth starts at 388.
            state.selection = 4
            _ = hosted.waitForStableRender()
            let revealed = try #require(probe.indicator)
            #expect(abs(revealed.maxX - (Self.size.width - margin)) < 1)

            // Already fully visible: nothing scrolls.
            state.selection = 3
            _ = hosted.waitForStableRender()
            #expect(abs(try #require(probe.indicator).maxX - (revealed.minX - Self.track)) < 1)
        }

        @Test("An earlier segment that grows does not push the selection under the edge fade")
        func revealsSelectionAfterResize() throws {
            let probe = PickerProbe()
            let state = SelectionBox()
            let hosted = host(SelectionHarness(state: state, probe: probe))
            defer { hosted.close() }
            let margin = DefaultTheme().spacing.fourUnits

            // The third segment is fully visible, so the row has not scrolled yet.
            state.selection = 2
            _ = hosted.waitForStableRender()
            state.firstWidth = 180
            _ = hosted.waitForStableRender()

            #expect(try #require(probe.indicator).maxX <= Self.size.width - margin + 1)
        }

        // MARK: Environment

        @Test("The nearest style wins over a container's")
        func stylePrecedence() {
            let probe = PickerProbe()
            let hosted = host(
                VStack(spacing: 0) {
                    SegmentedPicker(selection: .constant(0)) { ProbeSegments(widths: [30, 50], probe: probe) }
                        .segmentedPickerStyle(ProbeStyle(name: "inner", probe: probe))
                    SegmentedPicker(selection: .constant(0)) { ProbeSegments(widths: [30, 50], probe: probe) }
                }
                .segmentedPickerStyle(ProbeStyle(name: "outer", probe: probe))
            )
            defer { hosted.close() }

            #expect(probe.renderedStyles == ["inner", "outer"])

        }

        @Test("Without a style the picker draws as the automatic style")
        func defaultStyle() throws {
            let picker = SegmentedPicker(selection: .constant(0)) {
                Text("One").tag(0)
                Text("Two").tag(1)
            }
            let defaulted = host(picker)
            defer { defaulted.close() }
            let automatic = host(picker.segmentedPickerStyle(.automatic))
            defer { automatic.close() }
            let prominent = host(picker.segmentedPickerStyle(.prominent))
            defer { prominent.close() }

            let reference = try #require(defaulted.renderPNG())
            #expect(!automatic.rendersDifferently(from: reference))
            #expect(prominent.rendersDifferently(from: reference))
        }

        @Test("The nearest sizing and overflow win over a container's")
        func sizingPrecedence() throws {
            let inherited = PickerProbe()
            let overridden = PickerProbe()
            let hosted = host(
                VStack(alignment: .leading, spacing: 0) {
                    SegmentedPicker(selection: .constant(0)) { ProbeSegments(widths: [30, 50], probe: inherited) }
                        .segmentedPickerStyle(ProbeStyle(name: "inherited", probe: inherited))
                    SegmentedPicker(selection: .constant(0)) { ProbeSegments(widths: [30, 50], probe: overridden) }
                        .segmentedPickerSizing(.intrinsic)
                        .segmentedPickerStyle(ProbeStyle(name: "overridden", probe: overridden))
                }
                .segmentedPickerSizing(.equal)
            )
            defer { hosted.close() }

            #expect(inherited.body?.width == 400)
            #expect(overridden.body?.width == 30 + 50 + 4 * Self.inset + 3 * Self.track)
        }

        @Test("A style can forward to a built-in style and still read the environment")
        func forwardingStyle() throws {
            let probe = PickerProbe()
            let hosted = host(
                SegmentedPicker(selection: .constant(0)) { ProbeSegments(widths: [30, 50], probe: probe) }
                    .segmentedPickerStyle(ForwardingStyle(probe: probe))
            )
            defer { hosted.close() }

            #expect(try #require(probe.indicator).width == 30 + 2 * Self.inset)
        }

        private func clickRow(atX x: CGFloat, in window: NSWindow) throws {
            // AppKit window coordinates start at the bottom; the picker's middle is 22 from the top.
            try click(at: CGPoint(x: x, y: Self.size.height - 22), in: window)
        }
    }

    @MainActor
    @Observable
    private final class SelectionBox {
        var selection = 0
        var firstWidth: CGFloat = 60
    }

    private struct SelectionHarness: View {
        @Bindable var state: SelectionBox
        let probe: PickerProbe

        var body: some View {
            SegmentedPicker(selection: $state.selection) {
                ProbeSegments(
                    widths: [state.firstWidth] + Array(repeating: 60, count: 11),
                    probe: probe)
            }
            .segmentedPickerStyle(ProbeStyle(name: "probe", probe: probe))
        }
    }
#endif
