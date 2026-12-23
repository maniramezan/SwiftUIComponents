import Foundation
import Testing

@testable import Components

/// Regression coverage for the localized strings introduced by the
/// accessibility pass (error banner label, typing indicator, button loading
/// value). These resolve to concrete values, so we can assert them directly
/// without view introspection.
@MainActor
@Suite("Accessibility strings")
struct AccessibilityStringsTests {

    @Test("menu picker list label resolves to \"Options\"")
    func menuPickerOptionsLabel() {
        #expect(String(localized: Strings.MenuPicker.options) == "Options")
    }

    @Test("floating action expansion states resolve in the package bundle")
    func floatingActionExpansionStates() {
        #expect(String(localized: Strings.FloatingAction.expanded) == "Expanded")
        #expect(String(localized: Strings.FloatingAction.collapsed) == "Collapsed")
    }

    @Test("error banner accessibility label prefixes the message with \"Error:\"")
    func errorBannerLabel() {
        let resolved = String(localized: Strings.ErrorView.accessibilityLabel("Network unavailable"))
        #expect(resolved == "Error: Network unavailable")
    }

    @Test("typing indicator label resolves to \"Typing\"")
    func typingIndicatorLabel() {
        let resolved = String(localized: Strings.Chat.typingIndicator)
        #expect(resolved == "Typing")
    }

    @Test("button loading value resolves to \"Loading\"")
    func buttonLoadingValue() {
        let resolved = String(localized: Strings.Button.loading)
        #expect(resolved == "Loading")
    }

    @Test("flip card action resolves to \"Flip\"")
    func flipCardAction() {
        let resolved = String(localized: Strings.FlipCard.flipAction)
        #expect(resolved == "Flip")
    }

    @Test("flip card hint resolves to its full sentence")
    func flipCardHint() {
        let resolved = String(localized: Strings.FlipCard.flipHint)
        #expect(resolved == "Double tap to flip the card")
    }

    @Test("chat speaker labels resolve per role")
    func chatSpeakerLabels() {
        #expect(String(localized: Strings.Chat.speaker(.user)) == "You")
        #expect(String(localized: Strings.Chat.speaker(.assistant)) == "Assistant")
        #expect(String(localized: Strings.Chat.speaker(.system)) == "System")
    }

    @Test("default search placeholder resolves to \"Search\"")
    func searchPlaceholder() {
        #expect(String(localized: Strings.Search.placeholder) == "Search")
    }

    @Test("default chat composer placeholder resolves to \"Message\"")
    func chatComposerPlaceholder() {
        #expect(String(localized: Strings.ChatComposer.placeholder) == "Message")
    }

    @Test("chat composer field name resolves to \"Message\" independent of the placeholder")
    func chatComposerFieldLabel() {
        #expect(String(localized: Strings.ChatComposer.fieldLabel) == "Message")
    }
}
