#if canImport(AppKit)
    import AppKit
    import SwiftUI
    import TestCommonsUI
    import Testing

    /// Sends a left mouse click to `location`, in the window's bottom-left based coordinates.
    @MainActor
    func sendClick(at location: CGPoint, in window: NSWindow) throws {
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

    /// One node of a hosted view's accessibility tree.
    struct AccessibilitySnapshot {
        let role: NSAccessibility.Role?
        let label: String
        let isSelected: Bool
        let actionNames: [String]
        let press: @MainActor () -> Bool
    }

    /// Flattens the accessibility tree AppKit exposes for a hosted view.
    ///
    /// SwiftUI builds the tree only for an assistive client, so this announces one first.
    /// Its nodes answer the accessibility selectors without conforming to
    /// `NSAccessibilityProtocol`, hence the dynamic lookup.
    @MainActor
    func accessibilitySnapshots<Content: View>(of hosted: HostedView<Content>) -> [AccessibilitySnapshot] {
        NSApplication.shared.perform(
            NSSelectorFromString("accessibilitySetValue:forAttribute:"), with: true, with: "AXEnhancedUserInterface")
        _ = hosted.renderPNG()
        RunLoop.current.run(until: Date().addingTimeInterval(0.2))
        var result: [AccessibilitySnapshot] = []
        var pending: [Any] = hosted.hosting.accessibilityChildren() ?? []
        while !pending.isEmpty {
            let element = pending.removeFirst() as AnyObject
            let title: String? = element.accessibilityTitle?() ?? nil
            let value: Any? = element.accessibilityValue?() ?? nil
            let label: String? = element.accessibilityLabel?() ?? nil
            let actions: [NSAccessibilityCustomAction] = element.accessibilityCustomActions?() ?? []
            result.append(
                AccessibilitySnapshot(
                    role: element.accessibilityRole?() ?? nil,
                    label: [title, label, value as? String].compactMap(\.self).joined(separator: " "),
                    isSelected: element.isAccessibilitySelected?() ?? false,
                    actionNames: actions.map(\.name),
                    press: { element.accessibilityPerformPress?() ?? false }
                ))
            pending.append(contentsOf: (element.accessibilityChildren?() ?? nil) ?? [])
        }
        return result
    }
#endif
