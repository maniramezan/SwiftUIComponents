import SwiftUI

/// The menu presentation of ``MenuPicker``: a SwiftUI `Menu` holding an inline `Picker`, which
/// keeps one entry per option, even when titles repeat, and checks the selected one.
struct MenuPickerDropdown<SelectionValue: Hashable>: View {
    let options: [MenuPickerOption<SelectionValue>]
    @Binding var selection: SelectionValue
    let selectedTitle: String?

    var body: some View {
        Menu {
            Picker(selection: $selection) {
                ForEach(options) { option in
                    Text(option.title).tag(option.id)
                }
            } label: {
                Text(Strings.MenuPicker.options)
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            MenuPickerTriggerLabel(titles: options.map(\.title), selectedTitle: selectedTitle)
        }
        // The button style draws the label as written, which the macOS menu styles do not.
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .modifier(MenuPickerTriggerAccessibility(selectedTitle: selectedTitle))
    }
}
