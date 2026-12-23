import SwiftUI

/// Names a ``MenuPicker`` trigger after its selected value.
struct MenuPickerTriggerAccessibility: ViewModifier {
    let selectedTitle: String?

    func body(content: Content) -> some View {
        content.accessibilityLabel(
            selectedTitle.map { Text(Strings.MenuPicker.selectedOption($0)) } ?? Text(Strings.MenuPicker.options))
    }
}
