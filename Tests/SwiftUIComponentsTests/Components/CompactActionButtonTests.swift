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

            try click(at: CGPoint(x: size.width / 2, y: size.height / 2), in: hosted.window)

            #expect(taps == (isDisabled ? 0 : 1))
        }
    }
#endif
