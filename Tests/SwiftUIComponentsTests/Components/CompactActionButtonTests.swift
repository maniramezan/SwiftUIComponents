#if canImport(AppKit)
    import AppKit
    import Components
    import SwiftUI
    import TestCommonsUI
    import Testing

    @MainActor
    @Suite("CompactActionButton", .serialized)
    struct CompactActionButtonTests {
        @Test("SwiftUI's disabled modifier controls whether taps run the action", arguments: [false, true])
        func disabledModifier(isDisabled: Bool) throws {
            var taps = 0
            let size = CGSize(width: 200, height: 100)
            let hosted = HostedView(
                CompactActionButton(title: "Action", icon: "star") { taps += 1 }
                    .disabled(isDisabled)
                    .frame(width: size.width, height: size.height),
                size: size
            )
            defer { hosted.close() }

            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                let event = try #require(
                    NSEvent.mouseEvent(
                        with: type, location: CGPoint(x: 100, y: 50), modifierFlags: [],
                        timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: hosted.window.windowNumber,
                        context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
                    ))
                hosted.window.sendEvent(event)
                RunLoop.current.run(until: Date().addingTimeInterval(0.05))
            }

            #expect(taps == (isDisabled ? 0 : 1))
        }
    }
#endif
