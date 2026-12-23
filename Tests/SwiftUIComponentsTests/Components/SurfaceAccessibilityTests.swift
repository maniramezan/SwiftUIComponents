#if canImport(AppKit)
    import AppKit
    import DesignSystem
    import SwiftUI
    import TestCommonsUI
    import Testing

    @testable import Components

    @MainActor
    @Suite("Surface and feedback accessibility", .serialized)
    struct SurfaceAccessibilityTests {
        private let size = CGSize(width: 300, height: 200)

        @Test("A flip card is one button named by its visible face, and pressing it flips")
        func flipCardIsOneButton() throws {
            var faceUp = true
            let binding = Binding(get: { faceUp }, set: { faceUp = $0 })
            let hosted = HostedView(
                FlipCard(isFaceUp: binding) {
                    Text("Front face")
                } back: {
                    Text("Back face")
                },
                size: size
            )
            defer { hosted.close() }

            let elements = accessibilitySnapshots(of: hosted)
            let button = try #require(elements.first { $0.role == .button })
            #expect(button.label.contains("Front face"))
            #expect(!elements.contains { $0.label.contains("Back face") })
            #expect(elements.count == 1)

            #expect(button.press())
            #expect(!faceUp)
        }

        @Test("Clicking a flip card flips it")
        func flipCardClick() throws {
            var faceUp = true
            let binding = Binding(get: { faceUp }, set: { faceUp = $0 })
            let hosted = HostedView(
                FlipCard(isFaceUp: binding) {
                    Text("Front face")
                } back: {
                    Text("Back face")
                }
                .frame(width: size.width, height: size.height),
                size: size
            )
            defer { hosted.close() }

            try sendClick(at: CGPoint(x: size.width / 2, y: size.height / 2), in: hosted.window)
            #expect(!faceUp)
        }

        @Test("Only the visible face of a flip card takes clicks", arguments: [true, false])
        func flipCardHiddenFaceInput(isFaceUp: Bool) throws {
            var frontTaps = 0
            var backTaps = 0
            let hosted = HostedView(
                FlipCard(isFaceUp: .constant(isFaceUp)) {
                    Button("Front action") { frontTaps += 1 }
                } back: {
                    Button("Back action") { backTaps += 1 }
                }
                .frame(width: size.width, height: size.height),
                size: size
            )
            defer { hosted.close() }

            try sendClick(at: CGPoint(x: size.width / 2, y: size.height / 2), in: hosted.window)
            #expect(frontTaps == (isFaceUp ? 1 : 0))
            #expect(backTaps == (isFaceUp ? 0 : 1))
        }

        @Test("A selectable card reports its selection", arguments: [true, false])
        func selectableCardSelection(isSelected: Bool) throws {
            let hosted = HostedView(
                Button {
                } label: {
                    Text("Option").padding().designSelectableCardSurface(isSelected: isSelected)
                }
                .buttonStyle(.plain),
                size: size
            )
            defer { hosted.close() }

            let button = try #require(accessibilitySnapshots(of: hosted).first { $0.role == .button })
            #expect(button.isSelected == isSelected)
        }

        @Test("Decorative notice icons are hidden from assistive technologies")
        func decorativeIconsAreHidden() {
            let hosted = HostedView(
                VStack {
                    AssistantUpgradeNotice(message: "Message", upgradeTitle: "Upgrade") {}
                    AssistantUnavailableBanner(reason: "Reason")
                },
                size: size
            )
            defer { hosted.close() }

            let elements = accessibilitySnapshots(of: hosted)
            #expect(elements.contains { $0.label.contains("Reason") })
            #expect(!elements.contains { $0.role == .image })
        }

        @Test("A section header action responds across the minimum hit target, not just its text")
        func sectionHeaderHitTarget() throws {
            var taps = 0
            let hosted = HostedView(
                SectionHeader(title: "Items", actionLabel: "All") { taps += 1 }
                    .frame(width: size.width, height: size.height),
                size: size
            )
            defer { hosted.close() }

            let theme = DefaultTheme()
            let target = theme.controls.minimumHitTarget
            let center = CGPoint(x: size.width - theme.spacing.twoUnits - target / 2, y: size.height / 2)
            let reach = target / 2 - 2
            for offset in [CGPoint(x: 0, y: reach), CGPoint(x: 0, y: -reach), CGPoint(x: -reach, y: 0)] {
                try sendClick(at: CGPoint(x: center.x + offset.x, y: center.y + offset.y), in: hosted.window)
            }
            #expect(taps == 3)
        }
    }
#endif
