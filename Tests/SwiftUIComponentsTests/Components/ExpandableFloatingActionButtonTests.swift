import DesignSystem
import SwiftUI
import TestCommonsUI
import Testing

@testable import Components

#if os(macOS)
    import AppKit
#endif

@Suite("Floating action layout geometry")
struct FloatingActionButtonGeometryTests {
    @Test("vertical strips reserve the trigger and gap", arguments: [FloatingActionButtonDirection.up, .down])
    func verticalFrames(direction: FloatingActionButtonDirection) {
        let frames = FloatingActionButtonLayoutMath.frames(
            container: CGSize(width: 300, height: 240), trigger: CGSize(width: 48, height: 48),
            direction: direction, layoutDirection: .leftToRight, gap: 8
        )
        #expect(frames.trigger.minX == 252)
        #expect(frames.trigger.minY == (direction == .up ? 192 : 0))
        #expect(frames.actions == CGRect(x: 0, y: direction == .up ? 0 : 56, width: 300, height: 184))
        #expect(!frames.trigger.intersects(frames.actions))
    }

    @Test("horizontal directions mirror their physical expansion", arguments: [false, true])
    func horizontalFrames(rightToLeft: Bool) {
        let layoutDirection: LayoutDirection = rightToLeft ? .rightToLeft : .leftToRight
        let leading = FloatingActionButtonLayoutMath.frames(
            container: CGSize(width: 300, height: 120), trigger: CGSize(width: 48, height: 48),
            direction: .leading, layoutDirection: layoutDirection, gap: 8
        )
        let trailing = FloatingActionButtonLayoutMath.frames(
            container: CGSize(width: 300, height: 120), trigger: CGSize(width: 48, height: 48),
            direction: .trailing, layoutDirection: layoutDirection, gap: 8
        )
        #expect(leading.trigger == CGRect(x: rightToLeft ? 0 : 252, y: 36, width: 48, height: 48))
        #expect(trailing.trigger == CGRect(x: rightToLeft ? 252 : 0, y: 36, width: 48, height: 48))
        #expect(leading.actions == CGRect(x: rightToLeft ? 56 : 0, y: 0, width: 244, height: 120))
        #expect(trailing.actions == CGRect(x: rightToLeft ? 0 : 56, y: 0, width: 244, height: 120))
    }

    @Test(
        "leading-edge vertical triggers pin to the logical leading edge",
        arguments: [FloatingActionButtonDirection.up, .down], [false, true])
    func verticalLeadingEdgeFrames(direction: FloatingActionButtonDirection, rightToLeft: Bool) {
        let frames = FloatingActionButtonLayoutMath.frames(
            container: CGSize(width: 300, height: 240), trigger: CGSize(width: 48, height: 48),
            direction: direction, layoutDirection: rightToLeft ? .rightToLeft : .leftToRight, gap: 8,
            edge: .leading
        )
        #expect(frames.trigger.minX == (rightToLeft ? 252 : 0))
        #expect(frames.trigger.minY == (direction == .up ? 192 : 0))
        #expect(frames.actions == CGRect(x: 0, y: direction == .up ? 0 : 56, width: 300, height: 184))
    }

    @Test(
        "horizontal directions ignore the requested edge",
        arguments: [FloatingActionButtonDirection.leading, .trailing], [false, true])
    func horizontalIgnoresEdge(direction: FloatingActionButtonDirection, rightToLeft: Bool) {
        let layoutDirection: LayoutDirection = rightToLeft ? .rightToLeft : .leftToRight
        let size = CGSize(width: 300, height: 120)
        let trigger = CGSize(width: 48, height: 48)
        let trailing = FloatingActionButtonLayoutMath.frames(
            container: size, trigger: trigger, direction: direction, layoutDirection: layoutDirection, gap: 8
        )
        let leading = FloatingActionButtonLayoutMath.frames(
            container: size, trigger: trigger, direction: direction, layoutDirection: layoutDirection, gap: 8,
            edge: .leading
        )
        #expect(leading == trailing)
    }

    @Test("vertical triggers use the logical trailing edge in right-to-left layouts")
    func verticalRightToLeft() {
        let frames = FloatingActionButtonLayoutMath.frames(
            container: CGSize(width: 300, height: 240), trigger: CGSize(width: 48, height: 48),
            direction: .up, layoutDirection: .rightToLeft, gap: 8
        )
        #expect(frames.trigger.minX == 0)
    }

    @Test(
        "insufficient presentation space never produces a negative viewport",
        arguments: FloatingActionButtonDirection.allCases)
    func insufficientSpace(direction: FloatingActionButtonDirection) {
        let frames = FloatingActionButtonLayoutMath.frames(
            container: CGSize(width: 20, height: 20), trigger: CGSize(width: 48, height: 48),
            direction: direction, layoutDirection: .leftToRight, gap: 8
        )
        #expect(frames.actions.width >= 0)
        #expect(frames.actions.height >= 0)
        #expect(direction.isHorizontal ? frames.actions.width == 0 : frames.actions.height == 0)
    }

    @Test("concealed offsets point back toward the trigger")
    func concealedOffsets() {
        #expect(offset(.up) == CGSize(width: 0, height: 8))
        #expect(offset(.down) == CGSize(width: 0, height: -8))
        #expect(offset(.leading) == CGSize(width: 8, height: 0))
        #expect(offset(.trailing) == CGSize(width: -8, height: 0))
        #expect(offset(.leading, .rightToLeft) == CGSize(width: -8, height: 0))
        #expect(offset(.trailing, .rightToLeft) == CGSize(width: 8, height: 0))
    }

    @Test("Reduce Motion removes translation in every direction", arguments: FloatingActionButtonDirection.allCases)
    func reducedMotionOffsets(direction: FloatingActionButtonDirection) {
        #expect(
            FloatingActionButtonLayoutMath.concealedOffset(
                direction: direction, layoutDirection: .leftToRight, distance: 8, reducingMotion: true
            ) == .zero
        )
    }

    @Test("item ordering and initial scroll anchors start nearest the trigger")
    func directionMetadata() {
        #expect(FloatingActionButtonDirection.up.reversesItems)
        #expect(FloatingActionButtonDirection.leading.reversesItems)
        #expect(!FloatingActionButtonDirection.down.reversesItems)
        #expect(!FloatingActionButtonDirection.trailing.reversesItems)
        #expect(FloatingActionButtonDirection.up.scrollAnchor() == .bottomTrailing)
        #expect(FloatingActionButtonDirection.down.scrollAnchor() == .topTrailing)
        #expect(FloatingActionButtonDirection.leading.scrollAnchor() == .trailing)
        #expect(FloatingActionButtonDirection.trailing.scrollAnchor() == .leading)
        #expect(FloatingActionButtonDirection.up.scrollAnchor(edge: .leading) == .bottomLeading)
        #expect(FloatingActionButtonDirection.down.scrollAnchor(edge: .leading) == .topLeading)
        #expect(FloatingActionButtonDirection.leading.scrollAnchor(edge: .leading) == .trailing)
        #expect(FloatingActionButtonDirection.trailing.scrollAnchor(edge: .leading) == .leading)
    }

    private func offset(
        _ direction: FloatingActionButtonDirection,
        _ layoutDirection: LayoutDirection = .leftToRight
    ) -> CGSize {
        FloatingActionButtonLayoutMath.concealedOffset(
            direction: direction, layoutDirection: layoutDirection, distance: 8
        )
    }
}

@MainActor
@Suite("Floating action interactions")
struct FloatingActionButtonInteractionTests {
    @Test("repeated activation reverses expansion immediately")
    func toggleExpansion() {
        let state = FloatingActionTestState()
        let binding = Binding(get: { state.expanded }, set: { state.expanded = $0 })
        for _ in 0..<5 {
            FloatingActionButtonInteraction.toggle(
                isExpanded: binding, hasItems: true, isEnabled: true, restoreFocus: {})
        }
        #expect(state.expanded)
        FloatingActionButtonInteraction.toggle(
            isExpanded: binding, hasItems: true, isEnabled: true, restoreFocus: {})
        #expect(!state.expanded)
    }

    @Test("empty and disabled triggers cannot toggle")
    func disabledToggle() {
        let state = FloatingActionTestState()
        let binding = Binding(get: { state.expanded }, set: { state.expanded = $0 })
        var restorations = 0
        FloatingActionButtonInteraction.toggle(
            isExpanded: binding, hasItems: false, isEnabled: true, restoreFocus: { restorations += 1 })
        FloatingActionButtonInteraction.toggle(
            isExpanded: binding, hasItems: true, isEnabled: false, restoreFocus: { restorations += 1 })
        #expect(!state.expanded)
        #expect(restorations == 0)
    }

    @Test("selection invokes once and applies collapse before the callback", arguments: [false, true])
    func selectionPolicy(collapses: Bool) {
        let state = FloatingActionTestState()
        state.expanded = true
        let binding = Binding(get: { state.expanded }, set: { state.expanded = $0 })
        var calls = 0
        FloatingActionButtonInteraction.select(
            7, isExpanded: binding, isEnabled: true, collapsesOnSelection: collapses, restoreFocus: {}
        ) { selected in
            #expect(selected == 7)
            #expect(state.expanded == !collapses)
            calls += 1
        }
        #expect(calls == 1)
    }

    @Test("disabled or collapsed actions cannot dispatch callbacks")
    func preventsHiddenSelection() {
        let state = FloatingActionTestState()
        let binding = Binding(get: { state.expanded }, set: { state.expanded = $0 })
        var calls = 0
        FloatingActionButtonInteraction.select(
            0, isExpanded: binding, isEnabled: true, collapsesOnSelection: true, restoreFocus: { calls += 1 }
        ) { _ in calls += 1 }
        state.expanded = true
        FloatingActionButtonInteraction.select(
            0, isExpanded: binding, isEnabled: false, collapsesOnSelection: true, restoreFocus: { calls += 1 }
        ) { _ in calls += 1 }
        #expect(calls == 0)
        #expect(state.expanded)
    }
}

@MainActor
@Suite("Floating action focus restoration")
struct FloatingActionFocusRestorationTests {
    @Test("collapsing with the trigger returns focus to it")
    func triggerCollapse() {
        let state = FloatingActionTestState()
        state.expanded = true
        let binding = Binding(get: { state.expanded }, set: { state.expanded = $0 })
        var restorations = 0
        FloatingActionButtonInteraction.toggle(
            isExpanded: binding, hasItems: true, isEnabled: true, restoreFocus: { restorations += 1 })
        #expect(!state.expanded)
        #expect(restorations == 1)
    }

    @Test("dismissing returns focus only when there was something to collapse")
    func dismissal() {
        let state = FloatingActionTestState()
        state.expanded = true
        let binding = Binding(get: { state.expanded }, set: { state.expanded = $0 })
        var restorations = 0
        FloatingActionButtonInteraction.collapse(isExpanded: binding) { restorations += 1 }
        FloatingActionButtonInteraction.collapse(isExpanded: binding) { restorations += 1 }
        #expect(!state.expanded)
        #expect(restorations == 1)
    }

    @Test("a collapsing selection returns focus before the callback can move it", arguments: [false, true])
    func selection(collapses: Bool) {
        let state = FloatingActionTestState()
        state.expanded = true
        let binding = Binding(get: { state.expanded }, set: { state.expanded = $0 })
        var events: [String] = []
        FloatingActionButtonInteraction.select(
            0, isExpanded: binding, isEnabled: true, collapsesOnSelection: collapses,
            restoreFocus: { events.append("focus") }
        ) { _ in events.append("select") }
        #expect(events == (collapses ? ["focus", "select"] : ["select"]))
    }
}

@MainActor
@Suite("Expandable floating action rendering", .serialized)
struct ExpandableFloatingActionButtonTests {
    @Test(
        "icon-only actions hide visual titles and can switch back to labeled actions",
        arguments: FloatingActionButtonDirection.allCases)
    func itemTitleVisibility(direction: FloatingActionButtonDirection) throws {
        let state = FloatingActionTestState()
        state.expanded = true
        state.direction = direction
        state.showsItemTitles = false
        state.items = [FloatingActionTestItem(id: 0, title: "First action")]
        let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        let iconsOnly = try #require(host.renderPNG())
        let iconWidth = try #require(state.itemFrames[0]).width
        #expect(iconWidth > 0)
        state.items = [FloatingActionTestItem(id: 0, title: "A different action title")]
        _ = host.waitForStableRender()
        #expect(host.renderPNG() == iconsOnly)
        state.showsItemTitles = true
        _ = host.waitForStableRender()
        #expect(host.renderPNG() != iconsOnly)
    }

    @Test("selected actions use the selected surface")
    func selectedItemsRenderSelected() throws {
        let state = FloatingActionTestState()
        state.expanded = true
        state.showsItemTitles = false
        let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        let unselected = try #require(host.renderPNG())
        state.selectedIDs = [0]
        _ = host.waitForStableRender()
        #expect(host.renderPNG() != unselected)
        state.selectedIDs = []
        _ = host.waitForStableRender()
        #expect(host.renderPNG() == unselected)
    }

    @Test(
        "leading-edge vertical actions align to the logical leading edge",
        arguments: [FloatingActionButtonDirection.up, .down], [false, true])
    func leadingEdgeActionAlignment(direction: FloatingActionButtonDirection, rightToLeft: Bool) throws {
        let state = FloatingActionTestState()
        state.expanded = true
        state.direction = direction
        state.edge = .leading
        state.rightToLeft = rightToLeft
        let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        let first = try #require(state.itemFrames[0])
        #expect(rightToLeft ? first.midX > 150 : first.midX < 150)
        state.edge = .trailing
        _ = host.waitForStableRender()
        let trailing = try #require(state.itemFrames[0])
        #expect(rightToLeft ? trailing.midX < 150 : trailing.midX > 150)
    }

    @Test(
        "all directions render expanded and collapsed", arguments: FloatingActionButtonDirection.allCases,
        [false, true])
    func rendersDirections(direction: FloatingActionButtonDirection, expanded: Bool) {
        let state = FloatingActionTestState()
        state.direction = direction
        state.expanded = expanded
        renderForCoverage(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        state.showsTitle = true
        renderForCoverage(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
    }

    @Test("overflowing long labels render in both layout directions", arguments: [false, true])
    func rendersOverflow(rightToLeft: Bool) {
        let state = FloatingActionTestState()
        state.expanded = true
        state.direction = .leading
        state.rightToLeft = rightToLeft
        state.items = (0..<8).map {
            FloatingActionTestItem(id: $0, title: "Action \($0) with a long descriptive label")
        }
        renderForCoverage(
            FloatingActionTestView(state: state)
                .dynamicTypeSize(.accessibility2)
                .preferredColorScheme(.dark),
            size: CGSize(width: 300, height: 240)
        )
    }

    @Test("an empty list resets expansion on installation and after external writes")
    func emptyItemsCollapse() {
        let state = FloatingActionTestState()
        state.expanded = true
        state.items = []
        let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        #expect(!state.expanded)
        state.expanded = true
        _ = host.waitForStableRender()
        #expect(!state.expanded)
    }

    @Test("hosted views respond to external binding, direction, and item changes")
    func externalChanges() throws {
        let state = FloatingActionTestState()
        state.showsTitle = true
        let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        let collapsed = try #require(host.renderPNG())
        let appearances = state.itemAppearances
        state.expanded = true
        _ = host.waitForStableRender()
        #expect(host.renderPNG() != collapsed)
        state.direction = .trailing
        state.items = Array(state.items.reversed())
        _ = host.waitForStableRender()
        #expect(host.renderPNG() != collapsed)
        #expect(state.itemAppearances == appearances)
        state.items = []
        _ = host.waitForStableRender()
        #expect(!state.expanded)
    }

    @Test(
        "overflow initially reveals the nearest action in either layout language",
        arguments: FloatingActionButtonDirection.allCases, [false, true])
    func firstActionVisible(direction: FloatingActionButtonDirection, rightToLeft: Bool) throws {
        let state = FloatingActionTestState()
        state.expanded = true
        state.direction = direction
        state.rightToLeft = rightToLeft
        state.items = (0..<8).map { FloatingActionTestItem(id: $0, title: "Action \($0)") }
        let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        let first = try #require(state.itemFrames[0])
        #expect(CGRect(x: 0, y: 0, width: 300, height: 240).contains(first))
        state.rightToLeft.toggle()
        _ = host.waitForStableRender()
        let mirroredFirst = try #require(state.itemFrames[0])
        #expect(CGRect(x: 0, y: 0, width: 300, height: 240).contains(mirroredFirst))
    }

    @Test(
        "vertical actions respect the scroll content width",
        arguments: [FloatingActionButtonDirection.up, .down], [false, true])
    func scrollContentWidth(direction: FloatingActionButtonDirection, rightToLeft: Bool) throws {
        let state = FloatingActionTestState()
        state.expanded = true
        state.direction = direction
        state.rightToLeft = rightToLeft
        state.scrollContentMargin = 17
        state.items = (0..<8).map { FloatingActionTestItem(id: $0, title: "Action \($0)") }
        let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        let first = try #require(state.itemFrames[0])
        let contentBounds = CGRect(x: 17, y: 0, width: 266, height: 240)
        #expect(contentBounds.contains(first))
        state.rightToLeft.toggle()
        _ = host.waitForStableRender()
        #expect(contentBounds.contains(try #require(state.itemFrames[0])))
    }

    @Test(
        "rendered custom layouts mirror exactly once", arguments: FloatingActionButtonDirection.allCases, [false, true])
    func renderedPlacement(direction: FloatingActionButtonDirection, rightToLeft: Bool) {
        assertRenderedPlacement(direction: direction, rightToLeft: rightToLeft, edge: .trailing)
    }

    @Test(
        "rendered leading-edge layouts mirror exactly once",
        arguments: [FloatingActionButtonDirection.up, .down], [false, true])
    func renderedLeadingPlacement(direction: FloatingActionButtonDirection, rightToLeft: Bool) {
        assertRenderedPlacement(direction: direction, rightToLeft: rightToLeft, edge: .leading)
    }

    private func assertRenderedPlacement(
        direction: FloatingActionButtonDirection, rightToLeft: Bool, edge: HorizontalEdge
    ) {
        let state = FloatingActionTestState()
        let layoutDirection: LayoutDirection = rightToLeft ? .rightToLeft : .leftToRight
        let view = FloatingActionButtonLayout(
            direction: direction, layoutDirection: layoutDirection, gap: 8, edge: edge
        ) {
            Color.clear
                .frame(width: 48, height: 48)
                .onGeometryChange(for: CGRect.self) { geometry in
                    geometry.frame(in: .named("presentation"))
                } action: {
                    state.triggerFrame = $0
                }
            Color.clear
        }
        .coordinateSpace(name: "presentation")
        .environment(\.layoutDirection, layoutDirection)
        let host = HostedView(view, size: CGSize(width: 300, height: 240))
        defer { host.close() }
        _ = host.waitForStableRender()
        let expected = FloatingActionButtonLayoutMath.frames(
            container: CGSize(width: 300, height: 240), trigger: CGSize(width: 48, height: 48),
            direction: direction, layoutDirection: layoutDirection, gap: 8, edge: edge
        )
        #expect(state.triggerFrame == expected.trigger)
    }

    #if os(macOS)
        @Test(
            "overflow can scroll to the final action", arguments: FloatingActionButtonDirection.allCases, [false, true])
        func scrollsToLastAction(direction: FloatingActionButtonDirection, rightToLeft: Bool) throws {
            let state = FloatingActionTestState()
            state.expanded = true
            state.direction = direction
            state.rightToLeft = rightToLeft
            state.items = (0..<8).map { FloatingActionTestItem(id: $0, title: "Action \($0)") }
            let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
            defer { host.close() }
            _ = host.waitForStableRender()
            let scroll = try #require(scrollViews(in: host.hosting).first)
            let document = try #require(scroll.documentView)
            let initial = scroll.contentView.bounds.origin
            let horizontalEnd = max(0, document.bounds.width - scroll.contentView.bounds.width)
            let verticalEnd = max(0, document.bounds.height - scroll.contentView.bounds.height)
            let destination =
                direction.isHorizontal
                ? CGPoint(x: initial.x < horizontalEnd / 2 ? horizontalEnd : 0, y: initial.y)
                : CGPoint(x: initial.x, y: initial.y < verticalEnd / 2 ? verticalEnd : 0)
            scroll.contentView.scroll(to: destination)
            scroll.reflectScrolledClipView(scroll.contentView)
            _ = host.waitForStableRender()
            let last = try #require(state.itemFrames[7])
            #expect(CGRect(x: 0, y: 0, width: 300, height: 240).contains(last))
        }

        @Test("real button clicks toggle and select while hidden actions cannot activate", arguments: [false, true])
        func pointerInteraction(showsItemTitles: Bool) throws {
            let state = FloatingActionTestState()
            state.showsItemTitles = showsItemTitles
            let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
            defer { host.close() }
            _ = host.waitForStableRender()
            try click(host, at: CGPoint(x: 276, y: 24))
            _ = host.waitForStableRender()
            #expect(state.expanded)
            try click(host, at: CGPoint(x: 276, y: 78))
            _ = host.waitForStableRender()
            #expect(state.selections == [0])
            #expect(!state.expanded)
            try click(host, at: CGPoint(x: 276, y: 78))
            #expect(state.selections == [0])
        }

        @Test("disabled actions and a disabled component ignore clicks")
        func disabledPointerInteraction() throws {
            let state = FloatingActionTestState()
            state.expanded = true
            state.firstItemDisabled = true
            let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
            defer { host.close() }
            _ = host.waitForStableRender()
            try click(host, at: CGPoint(x: 250, y: 78))
            #expect(state.selections.isEmpty)
            state.disabled = true
            _ = host.waitForStableRender()
            try click(host, at: CGPoint(x: 276, y: 24))
            #expect(state.expanded)
        }

        @Test("rapid trigger clicks reverse an animation without queued state changes")
        func rapidPointerInteraction() throws {
            let state = FloatingActionTestState()
            let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
            defer { host.close() }
            _ = host.waitForStableRender()
            for _ in 0..<5 {
                try click(host, at: CGPoint(x: 276, y: 24))
                RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.01))
            }
            _ = host.waitForStableRender()
            #expect(state.expanded)
            #expect(state.selections.isEmpty)
        }

        @Test("keyboard Escape dismisses the expanded action strip")
        func keyboardEscape() throws {
            let state = FloatingActionTestState()
            let host = HostedView(FloatingActionTestView(state: state), size: CGSize(width: 300, height: 240))
            defer { host.close() }
            host.window.makeKeyAndOrderFront(nil)
            _ = host.waitForStableRender()
            try click(host, at: CGPoint(x: 276, y: 24))
            _ = host.waitForStableRender()
            #expect(state.expanded)
            let event = try #require(
                NSEvent.keyEvent(
                    with: .keyDown, location: .zero, modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: host.window.windowNumber, context: nil,
                    characters: "\u{1b}", charactersIgnoringModifiers: "\u{1b}",
                    isARepeat: false, keyCode: 53
                )
            )
            host.window.sendEvent(event)
            _ = host.waitForStableRender()
            #expect(!state.expanded)
        }

        private func click<Content: View>(_ host: HostedView<Content>, at point: CGPoint) throws {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                let event = try #require(
                    NSEvent.mouseEvent(
                        with: type, location: point, modifierFlags: [],
                        timestamp: ProcessInfo.processInfo.systemUptime,
                        windowNumber: host.window.windowNumber, context: nil,
                        eventNumber: 0, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
                    )
                )
                host.window.sendEvent(event)
            }
        }

        private func scrollViews(in view: NSView) -> [NSScrollView] {
            (view as? NSScrollView).map { [$0] } ?? view.subviews.flatMap { scrollViews(in: $0) }
        }
    #endif
}

private struct FloatingActionTestItem: Identifiable {
    let id: Int
    let title: String
}

@MainActor
@Observable
private final class FloatingActionTestState {
    var expanded = false
    var direction = FloatingActionButtonDirection.up
    var edge = HorizontalEdge.trailing
    var selectedIDs: Set<Int> = []
    var disabled = false
    var firstItemDisabled = false
    var showsTitle = false
    var showsItemTitles = true
    var triggerFrame = CGRect.zero
    var scrollContentMargin: CGFloat = 0
    var rightToLeft = false
    var itemFrames: [Int: CGRect] = [:]
    var itemAppearances: [Int: Int] = [:]
    var selections: [Int] = []
    var items = [
        FloatingActionTestItem(id: 0, title: "First action"),
        FloatingActionTestItem(id: 1, title: "Second action"),
        FloatingActionTestItem(id: 2, title: "Third action"),
    ]
}

private struct FloatingActionTestView: View {
    @Bindable var state: FloatingActionTestState

    var body: some View {
        ExpandableFloatingActionButton(
            items: state.items,
            isExpanded: $state.expanded,
            direction: state.direction,
            edge: state.edge,
            showsTitle: state.showsTitle,
            showsItemTitles: state.showsItemTitles,
            isItemDisabled: { state.firstItemDisabled && $0.id == 0 },
            isItemSelected: { state.selectedIDs.contains($0.id) },
            onSelect: { state.selections.append($0.id) }
        ) { expanded in
            Label(expanded ? "Actions" : "More actions", systemImage: expanded ? "xmark" : "plus")
        } itemLabel: { item in
            Label(item.title, systemImage: "star")
                .onGeometryChange(for: CGRect.self) { geometry in
                    geometry.frame(in: .named("fabActions"))
                } action: {
                    state.itemFrames[item.id] = $0
                }
                .onAppear { state.itemAppearances[item.id, default: 0] += 1 }
        }
        .triggerAccessibilityIdentifier("fab.trigger")
        .itemAccessibilityIdentifier { "fab.item.\($0.id)" }
        .contentMargins(.horizontal, state.scrollContentMargin, for: .scrollContent)
        .coordinateSpace(name: "fabActions")
        .environment(\.layoutDirection, state.rightToLeft ? .rightToLeft : .leftToRight)
        .disabled(state.disabled)
    }
}

@MainActor
@Suite("Expandable floating action accessibility identifiers")
struct ExpandableFloatingActionIdentifierTests {
    @Test("identifiers default to nil")
    func defaults() {
        let button = makeButton()
        #expect(button.triggerIdentifier == nil)
        #expect(button.itemIdentifier(FloatingActionTestItem(id: 0, title: "First action")) == nil)
    }

    @Test("builder methods set and clear the trigger and item identifiers")
    func buildersSetAndClear() {
        let item = FloatingActionTestItem(id: 3, title: "Fourth action")
        let identified = makeButton()
            .triggerAccessibilityIdentifier("fab.trigger")
            .itemAccessibilityIdentifier { "fab.item.\($0.id)" }
        #expect(identified.triggerIdentifier == "fab.trigger")
        #expect(identified.itemIdentifier(item) == "fab.item.3")
        let cleared = identified.triggerAccessibilityIdentifier(nil).itemAccessibilityIdentifier { _ in nil }
        #expect(cleared.triggerIdentifier == nil)
        #expect(cleared.itemIdentifier(item) == nil)
    }

    private func makeButton() -> ExpandableFloatingActionButton<FloatingActionTestItem, Text, Text> {
        ExpandableFloatingActionButton(
            items: [FloatingActionTestItem(id: 0, title: "First action")],
            isExpanded: .constant(true),
            onSelect: { _ in }
        ) { _ in
            Text("Actions")
        } itemLabel: { item in
            Text(item.title)
        }
    }
}
