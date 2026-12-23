#if canImport(AppKit)
    import AppKit
    import Testing

    /// Sends a left click at `location`, in window coordinates with the origin at the bottom left.
    @MainActor
    func click(at location: CGPoint, in window: NSWindow) throws {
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
#endif
