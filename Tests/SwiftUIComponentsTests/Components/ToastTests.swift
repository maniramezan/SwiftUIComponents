@testable import Components
import SwiftUI
import Testing
import TestCommonsUI

#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

@MainActor
@Suite("Toast")
struct ToastTests {

    @Test("ToastView constructs for every role", arguments: [ToastRole.info, .success, .warning, .error])
    func toastViewRoles(role: ToastRole) {
        _ = ToastView("Message", role: role)
    }

    @Test("ToastView accepts a custom system image")
    func toastViewSystemImage() {
        _ = ToastView("Offline", role: .error, systemImage: "wifi.slash")
    }

    @Test("ToastAction handler is wired and runs on invocation")
    func toastActionHandlerRuns() {
        var didRun = false
        let action = ToastAction("Undo") { didRun = true }
        #expect(action.title == "Undo")
        action.handler()
        #expect(didRun)
    }

    @Test("ToastView constructs with a trailing action")
    func toastViewWithAction() {
        _ = ToastView("Item deleted", role: .info, action: .init("Undo") {})
    }

    @Test("convenience toast modifier constructs with defaults")
    func toastModifierDefaults() {
        _ = Text("Host").toast("Saved", role: .success, isPresented: .constant(true))
    }

    @Test("convenience toast modifier supports a persistent (nil) duration with action")
    func toastModifierPersistentWithAction() {
        _ = Text("Host").toast(
            "Item deleted",
            role: .info,
            isPresented: .constant(true),
            edge: .top,
            duration: nil,
            action: .init("Undo") {}
        )
    }

    @Test("convenience toast modifier treats action toasts as persistent")
    func toastModifierActionIgnoresDuration() {
        _ = Text("Host").toast(
            "Item deleted",
            role: .info,
            isPresented: .constant(true),
            duration: .seconds(3),
            action: .init("Undo") {}
        )
    }

    @Test("ViewBuilder toast modifier constructs with custom content")
    func toastModifierCustomContent() {
        _ = Text("Host").toast(isPresented: .constant(true), edge: .bottom, duration: .seconds(5)) {
            ToastView("Custom", role: .warning)
        }
    }

    @Test("toast modifier constructs on a full-bleed host")
    func toastModifierFullBleedHost() {
        render(
            Color.clear
                .ignoresSafeArea()
                .toast("Saved", role: .success, isPresented: .constant(true), edge: .bottom)
        )
    }
}

// MARK: - Helpers

extension ToastTests {

    @MainActor
    private func render<V: View>(_ view: V) {
        #if canImport(UIKit)
            let hostingController = UIHostingController(rootView: view)
            hostingController.view.frame = CGRect(origin: .zero, size: CGSize(width: 320, height: 200))
            hostingController.view.setNeedsLayout()
            hostingController.view.layoutIfNeeded()
        #elseif canImport(AppKit)
            let hostingController = NSHostingController(rootView: view)
            hostingController.view.frame = CGRect(origin: .zero, size: CGSize(width: 320, height: 200))
            hostingController.view.needsLayout = true
            hostingController.view.layoutSubtreeIfNeeded()
        #else
            _ = view
        #endif
    }
}

@MainActor
@Suite("Toast lifetime", .serialized)
struct ToastLifetimeTests {
    @Test("Adding an action cancels a mounted toast's pending dismissal")
    func addingActionCancelsDismissal() async throws {
        let model = ToastTestModel()
        let host = HostedView(ToastTestHost(model: model), size: CGSize(width: 320, height: 200))
        defer { host.close() }
        for _ in 0..<100 {
            if model.appeared { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(model.appeared)
        model.hasAction = true
        try await Task.sleep(for: .milliseconds(800))
        #expect(model.isPresented)
    }
}

@MainActor
@Observable
private final class ToastTestModel {
    var isPresented = true
    var hasAction = false
    var appeared = false
}

private struct ToastTestHost: View {
    @Bindable var model: ToastTestModel
    var body: some View {
        Color.clear
            .toast(
                "Message", isPresented: $model.isPresented, duration: .milliseconds(300),
                action: model.hasAction ? ToastAction("Action", handler: {}) : nil
            )
            .onAppear { model.appeared = true }
    }
}

@MainActor
@Suite("Toast replacement", .serialized)
struct ToastReplacementTests {
    @MainActor
    @Observable
    final class Model {
        var isPresented = true
        var message = "First"
        var systemImage: String?
        var announcements: [String] = []
    }

    private struct Host: View {
        @Bindable var model: Model
        let duration: Duration

        var body: some View {
            Color.clear.modifier(
                ToastModifier(
                    isPresented: $model.isPresented,
                    edge: .bottom,
                    duration: duration,
                    message: ToastMessage(text: model.message, role: .info, systemImage: model.systemImage),
                    announce: { model.announcements.append(String(localized: $0)) }
                ) {
                    Text(model.message)
                }
            )
        }
    }

    private func wait(until condition: () -> Bool) async throws {
        for _ in 0..<1500 {
            if condition() { return }
            try await Task.sleep(for: .milliseconds(10))
        }
        try #require(condition())
    }

    @Test("replacing a visible toast restarts its timer")
    func restartsTimer() async throws {
        let model = Model()
        let host = HostedView(Host(model: model, duration: .seconds(4)), size: CGSize(width: 320, height: 200))
        defer { host.close() }
        try await wait { !model.announcements.isEmpty }
        try await Task.sleep(for: .milliseconds(1500))
        try #require(model.isPresented)

        let clock = ContinuousClock()
        let replaced = clock.now
        model.message = "Second"
        // Apply the change now; an offscreen window may not update until something lays it out.
        _ = host.renderPNG()
        try await wait { model.announcements.count == 2 }
        try await wait { !model.isPresented }
        // A full new countdown; the original one would have ended 2.5 seconds after the replacement.
        #expect(clock.now - replaced >= .milliseconds(3900))
    }

    @Test("a replacement is announced, and a change that says the same thing is not")
    func announcesReplacement() async throws {
        let model = Model()
        let host = HostedView(Host(model: model, duration: .seconds(30)), size: CGSize(width: 320, height: 200))
        defer { host.close() }
        try await wait { model.announcements == ["Information: First"] }
        model.message = "Second"
        try await wait { model.announcements == ["Information: First", "Information: Second"] }
        model.systemImage = "star"
        try await Task.sleep(for: .milliseconds(200))
        #expect(model.announcements == ["Information: First", "Information: Second"])
    }
}

#if canImport(AppKit)
    @MainActor
    @Suite("Toast action target", .serialized)
    struct ToastActionTargetTests {
        @Test("the action responds across its minimum hit target, not only its text")
        func actionHitTarget() throws {
            var taps = 0
            let host = HostedView(
                ToastView("Item deleted", action: ToastAction("Go") { taps += 1 }),
                size: CGSize(width: 320, height: 68)
            )
            defer { host.close() }
            _ = host.waitForStableRender(minimumFrames: 3, requiredStableFrames: 2)
            // The 44 point target spans 260...304 across and 12...56 up; the text sits in its middle.
            try click(at: CGPoint(x: 282, y: 52), in: host.window)
            try click(at: CGPoint(x: 282, y: 16), in: host.window)
            #expect(taps == 2)
        }
    }
#endif

@MainActor
@Suite("Toast anchoring", .serialized)
struct ToastAnchorTests {

    private static let viewport = CGSize(width: 320, height: 300)
    private static let tallContentHeight: CGFloat = 900

    @Test("a bottom toast sits inside the bottom half of a view that fills the viewport")
    func bottomEdgeFillsViewport() async throws {
        let probe = ToastFrameProbe()
        let frame = try await measure(
            probe,
            Color.clear.toast(isPresented: .constant(true), edge: .bottom, duration: nil) { probe.content }
        )
        #expect(frame.maxY <= Self.viewport.height)
        #expect(frame.minY >= Self.viewport.height / 2)
    }

    @Test("a top toast sits inside the top half of a view that fills the viewport")
    func topEdgeFillsViewport() async throws {
        let probe = ToastFrameProbe()
        let frame = try await measure(
            probe,
            Color.clear.toast(isPresented: .constant(true), edge: .top, duration: nil) { probe.content }
        )
        #expect(frame.minY >= 0)
        #expect(frame.maxY <= Self.viewport.height / 2)
    }

    @Test("a bottom toast applied inside a ScrollView anchors to the end of its content, off-screen")
    func bottomEdgeInsideScrollViewIsOffScreen() async throws {
        let probe = ToastFrameProbe()
        let frame = try await measure(
            probe,
            ScrollView {
                Color.clear
                    .frame(height: Self.tallContentHeight)
                    .toast(isPresented: .constant(true), edge: .bottom, duration: nil) { probe.content }
            }
        )
        #expect(frame.minY > Self.viewport.height)
    }

    @Test("a bottom toast applied outside a ScrollView stays within the visible viewport")
    func bottomEdgeOutsideScrollViewIsVisible() async throws {
        let probe = ToastFrameProbe()
        let frame = try await measure(
            probe,
            ScrollView { Color.clear.frame(height: Self.tallContentHeight) }
                .toast(isPresented: .constant(true), edge: .bottom, duration: nil) { probe.content }
        )
        #expect(frame.maxY <= Self.viewport.height)
        #expect(frame.minY >= Self.viewport.height / 2)
    }

    private func measure<V: View>(_ probe: ToastFrameProbe, _ view: V) async throws -> CGRect {
        let host = HostedView(view, size: Self.viewport)
        defer { host.close() }
        for _ in 0..<100 {
            if probe.frame != nil { break }
            try await Task.sleep(for: .milliseconds(10))
        }
        try await Task.sleep(for: .milliseconds(200))
        return try #require(probe.frame)
    }
}

/// Records the window-space frame of the toast content it produces.
@MainActor
private final class ToastFrameProbe {
    var frame: CGRect?

    var content: some View {
        Color.red
            .frame(height: 40)
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: { [weak self] in
                self?.frame = $0
            }
    }
}
