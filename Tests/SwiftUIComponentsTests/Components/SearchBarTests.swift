import SwiftUI
import Testing

@testable import Components

@MainActor
@Suite("Search bar field identifier")
struct SearchBarTests {
    @Test("the field identifier defaults to nil")
    func defaultsToNil() {
        #expect(SearchBar(text: .constant("")).fieldIdentifier == nil)
    }

    @Test("the builder sets and clears the field identifier")
    func builderSetsAndClears() {
        let identified = SearchBar(text: .constant("")).fieldAccessibilityIdentifier("search.field")
        #expect(identified.fieldIdentifier == "search.field")
        #expect(identified.fieldAccessibilityIdentifier(nil).fieldIdentifier == nil)
    }
}

#if canImport(AppKit)
    import AppKit
    import TestCommonsUI

    @MainActor
    @Suite("Search bar interaction", .serialized)
    struct SearchBarInteractionTests {
        @MainActor
        @Observable
        final class Model {
            var text = "Query"
            var wantsFocus = false
            var isFocused = false
        }

        private struct Host: View {
            @Bindable var model: Model
            @FocusState private var isFocused: Bool

            var body: some View {
                SearchBar(text: $model.text)
                    .focused($isFocused)
                    .onChange(of: model.wantsFocus) { _, wantsFocus in isFocused = wantsFocus }
                    .onChange(of: isFocused) { _, isFocused in model.isFocused = isFocused }
            }
        }

        private func host(_ model: Model) -> HostedView<Host> {
            let host = HostedView(Host(model: model), size: CGSize(width: 320, height: 60))
            host.window.makeKeyAndOrderFront(nil)
            _ = host.waitForStableRender(minimumFrames: 3, requiredStableFrames: 2)
            return host
        }

        /// Runs the run loop instead of suspending: during a suspension another suite's window can
        /// become key, and the focus change never arrives.
        private func wait(until condition: () -> Bool) throws {
            for _ in 0..<200 {
                if condition() { return }
                RunLoop.current.run(until: Date().addingTimeInterval(0.01))
            }
            try #require(condition())
        }

        @Test("SwiftUI's focused(_:) on the bar focuses its text field")
        func nativeFocus() throws {
            let model = Model()
            let host = host(model)
            defer { host.close() }
            #expect(!model.isFocused)
            model.wantsFocus = true
            try wait { model.isFocused && host.window.firstResponder is NSTextView }
        }

        @Test("the clear button responds across its minimum hit target")
        func clearHitTarget() throws {
            let model = Model()
            let host = host(model)
            defer { host.close() }
            // The target spans 264...308 across; its glyph only covers the middle.
            try click(at: CGPoint(x: 267, y: 30), in: host.window)
            #expect(model.text.isEmpty)
        }

        @Test("a click beside the text field focuses it")
        func tapAnywhereFocuses() throws {
            let model = Model()
            let host = host(model)
            defer { host.close() }
            // The leading inset, outside the magnifying glass and the field.
            try click(at: CGPoint(x: 4, y: 30), in: host.window)
            try wait { model.isFocused }
        }
    }
#endif
