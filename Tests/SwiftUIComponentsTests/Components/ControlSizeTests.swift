#if canImport(AppKit)
    import AppKit
    import DesignSystem
    import SwiftUI
    import TestCommonsUI
    import Testing

    @testable import Components

    @MainActor
    @Suite("Control size", .serialized)
    struct ControlSizeTests {
        private func height(of view: some View) -> CGFloat {
            NSHostingController(rootView: view).sizeThatFits(in: CGSize(width: 400, height: 400)).height
        }

        @Test("Themed buttons and pills take their height from the theme", arguments: ControlSize.allCases)
        func heightFollowsControlSize(controlSize: ControlSize) {
            let expected = DefaultControls().metrics(for: controlSize).height

            #expect(height(of: ThemeButton("Action") {}.controlSize(controlSize)) == expected)
            #expect(height(of: PillChip("Option", isSelected: true) {}.controlSize(controlSize)) == expected)
            #expect(height(of: CompactActionButton(title: "Go", icon: "star") {}.controlSize(controlSize)) == expected)
            let picker = MenuPicker(items: [1, 2], id: \.self, selection: .constant(1), title: \.description)
            #expect(height(of: picker.controlSize(controlSize)) == expected)
        }

        @Test("A button with a clear fill responds across everything it draws, not just its text")
        func clearButtonRespondsInsideItsBounds() throws {
            var taps = 0
            let hosted = HostedView(
                Button("Action") { taps += 1 }
                    .buttonStyle(.theme(.secondary))
                    .controlSize(.small)
                    .frame(width: 200, height: 100),
                size: CGSize(width: 200, height: 100)
            )
            defer { hosted.close() }

            // The button draws from 34 to 66, with its text in the middle.
            try click(CGPoint(x: 100, y: 36), in: hosted.window)
            #expect(taps == 1)
            try click(CGPoint(x: 100, y: 20), in: hosted.window)
            #expect(taps == 1)
        }

        private func click(_ location: CGPoint, in window: NSWindow) throws {
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                let event = try #require(
                    NSEvent.mouseEvent(
                        with: type, location: location, modifierFlags: [],
                        timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                        context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
                    ))
                window.sendEvent(event)
                RunLoop.current.run(until: Date().addingTimeInterval(0.05))
            }
        }
    }
#endif
