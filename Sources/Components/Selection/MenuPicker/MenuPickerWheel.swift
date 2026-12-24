import SwiftUI

#if !os(macOS)

    /// Compact wheel-sheet presentation used by ``MenuPicker`` for long lists on iOS.
    struct MenuPickerWheel<SelectionValue: Hashable>: View {
        let options: [MenuPickerOption<SelectionValue>]
        @Binding var selection: SelectionValue
        let selectedTitle: String?

        @State private var isPresented = false

        var body: some View {
            Button {
                isPresented = true
            } label: {
                MenuPickerTriggerLabel(titles: options.map(\.title), selectedTitle: selectedTitle)
            }
            .buttonStyle(.plain)
            .modifier(MenuPickerTriggerAccessibility(selectedTitle: selectedTitle))
            .accessibilityHint(Text(Strings.MenuPicker.changeSelectionHint))
            .sheet(isPresented: $isPresented) {
                Picker(selection: $selection) {
                    ForEach(options) { option in
                        Text(option.title).tag(option.id)
                    }
                } label: {
                    Text(Strings.MenuPicker.options)
                }
                .pickerStyle(.wheel)
                // Tuned to comfortably fit a native wheel picker's fixed
                // row height plus its drag indicator; not a spacing/size
                // token value since it isn't a gap or a component metric.
                .presentationDetents([.height(220)])
                .presentationDragIndicator(.visible)
            }
        }
    }

#endif
