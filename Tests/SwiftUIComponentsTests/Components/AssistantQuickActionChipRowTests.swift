import DesignSystem
import SwiftUI
import Testing

#if canImport(AppKit)
    import AppKit
    import TestCommonsUI
#endif

@testable import Components

private enum PreviewAction: String, CaseIterable, Identifiable {
    case summarize, expand, rephrase, share
    var id: String { rawValue }
}

@MainActor
@Suite("AssistantQuickActionChipRow")
struct AssistantQuickActionChipRowTests {

    @Test("action states support use, disable, hide, and renewal")
    func actionStates() {
        var states: [PreviewAction: AssistantQuickActionState] = [
            .summarize: .available,
            .expand: .disabled,
            .rephrase: .hidden,
        ]

        states[.summarize] = .used
        #expect(states[.summarize] == .used)
        #expect(states[.expand] == .disabled)
        #expect(states[.rephrase] == .hidden)

        states[.summarize] = .available
        #expect(states[.summarize] == .available)
    }

    @Test("row accepts a dynamic action collection and state resolver")
    func dynamicActions() {
        _ = AssistantQuickActionChipRow<PreviewAction>(
            actions: [.summarize, .expand, .rephrase, .share],
            isInteractionEnabled: true,
            state: {
                switch $0 {
                case .summarize: .used
                case .expand: .available
                case .rephrase: .disabled
                case .share: .hidden
                }
            },
            label: { $0.rawValue.capitalized },
            systemImage: { _ in "sparkles" },
            onSelect: { _ in }
        )
    }

    @Test("row renders every visible action state")
    func visibleStatesRender() {
        renderForCoverage(
            AssistantQuickActionChipRow<PreviewAction>(
                actions: PreviewAction.allCases,
                isInteractionEnabled: true,
                state: {
                    switch $0 {
                    case .summarize: .used
                    case .expand: .available
                    case .rephrase: .disabled
                    case .share: .hidden
                    }
                },
                label: { $0.rawValue.capitalized },
                onSelect: { _ in }
            )
        )
    }

    @Test("chip identifiers default to none and the builder resolves one per action")
    func chipIdentifiers() {
        let row = AssistantQuickActionChipRow<PreviewAction>(
            actions: PreviewAction.allCases,
            isInteractionEnabled: true,
            label: { $0.rawValue.capitalized },
            onSelect: { _ in }
        )
        #expect(row.chipIdentifier(.summarize) == nil)

        let identified = row.chipAccessibilityIdentifier { $0 == .share ? nil : "chip.\($0.rawValue)" }
        #expect(identified.chipIdentifier(.summarize) == "chip.summarize")
        #expect(identified.chipIdentifier(.share) == nil)
        renderForCoverage(identified)
    }

    @Test("row renders with global interaction disabled")
    func globallyDisabledRenders() {
        renderForCoverage(
            AssistantQuickActionChipRow<PreviewAction>(
                actions: [.summarize],
                isInteractionEnabled: false,
                label: { $0.rawValue.capitalized },
                onSelect: { _ in }
            )
        )
    }
}

@MainActor
@Suite("AssistantQuickActionChipForegroundRole")
struct AssistantQuickActionChipForegroundRoleTests {

    @Test("selected always resolves to onSelectedFill regardless of enablement")
    func selectedResolvesToOnSelectedFill() {
        #expect(AssistantQuickActionChipForegroundRole.resolve(isSelected: true, isEnabled: true) == .onSelectedFill)
        #expect(AssistantQuickActionChipForegroundRole.resolve(isSelected: true, isEnabled: false) == .onSelectedFill)
    }

    @Test("not selected and enabled resolves to primaryText")
    func enabledResolvesToPrimaryText() {
        #expect(AssistantQuickActionChipForegroundRole.resolve(isSelected: false, isEnabled: true) == .primaryText)
    }

    @Test("not selected and disabled resolves to disabledText")
    func disabledResolvesToDisabledText() {
        #expect(AssistantQuickActionChipForegroundRole.resolve(isSelected: false, isEnabled: false) == .disabledText)
    }
}

#if canImport(AppKit)
    /// Gives each chip text role a saturated color of its own, so a rendered pixel names the
    /// role that drew it.
    private struct ChipProbeColors: ColorTheme {
        @MainActor var background: Color { .white }
        @MainActor var container: Color { .white }
        @MainActor var containerSecondary: Color { .white }
        @MainActor var primary: Color { .red }
        @MainActor var onPrimary: Color { Color(red: 0, green: 0, blue: 1) }
        @MainActor var textPrimary: Color { .black }
        @MainActor var textSecondary: Color { .black }
        @MainActor var textTertiary: Color { .black }
        @MainActor var border: Color { .black }
        @MainActor var separator: Color { .black }
        @MainActor var error: Color { .black }
        @MainActor var onError: Color { .white }
        @MainActor var success: Color { .black }
        @MainActor var warning: Color { .black }
        @MainActor var disabled: Color { Color(red: 0, green: 1, blue: 0) }
    }

    @MainActor
    @Suite("Assistant quick action chip colors", .serialized)
    struct AssistantQuickActionChipColorTests {
        enum DisabledCause: CaseIterable {
            case actionState
            case rowInteraction
            case environment
        }

        @Test("a chip that cannot be selected draws its title in the disabled color", arguments: DisabledCause.allCases)
        func disabledTitleColor(cause: DisabledCause) throws {
            let bitmap = try render(
                state: cause == .actionState ? .disabled : .available,
                isInteractionEnabled: cause != .rowInteraction,
                isEnabled: cause != .environment
            )

            #expect(contains(bitmap) { red, green, blue in green > 0.8 && red < 0.4 && blue < 0.4 })
        }

        @Test("a used chip draws its title in the on-primary color without dimming it")
        func usedTitleColor() throws {
            let bitmap = try render(state: .used)

            #expect(contains(bitmap) { red, green, blue in blue > 0.8 && red < 0.4 && green < 0.4 })
        }

        @Test("an available chip uses neither the disabled nor the on-primary color")
        func availableTitleColor() throws {
            let bitmap = try render(state: .available)

            #expect(!contains(bitmap) { red, green, blue in green > 0.8 && red < 0.4 && blue < 0.4 })
            #expect(!contains(bitmap) { red, green, blue in blue > 0.8 && red < 0.4 && green < 0.4 })
        }

        private func render(
            state: AssistantQuickActionState, isInteractionEnabled: Bool = true, isEnabled: Bool = true
        ) throws -> NSBitmapImageRep {
            let size = CGSize(width: 200, height: 60)
            let hosted = HostedView(
                AssistantQuickActionChipRow(
                    actions: [ProbeAction()], isInteractionEnabled: isInteractionEnabled, state: { _ in state },
                    label: { _ in "MMMM" }, onSelect: { _ in }
                )
                .disabled(!isEnabled)
                .designTheme(DefaultTheme(colors: ChipProbeColors()))
                .frame(width: size.width, height: size.height)
                .background(Color.white),
                size: size, scale: 2
            )
            defer { hosted.close() }
            #expect(hosted.waitForStableRender())
            let png = try #require(hosted.renderPNG())
            return try #require(NSBitmapImageRep(data: png))
        }

        private func contains(
            _ bitmap: NSBitmapImageRep, where matches: (CGFloat, CGFloat, CGFloat) -> Bool
        ) -> Bool {
            (0..<bitmap.pixelsWide).contains { column in
                (0..<bitmap.pixelsHigh).contains { row in
                    guard let color = bitmap.colorAt(x: column, y: row) else { return false }
                    return matches(color.redComponent, color.greenComponent, color.blueComponent)
                }
            }
        }
    }

    private struct ProbeAction: Identifiable {
        let id = "probe"
    }
#endif
