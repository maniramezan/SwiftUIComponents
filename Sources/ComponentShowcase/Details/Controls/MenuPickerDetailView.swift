import Components
import DesignSystem
import SwiftUI

private struct Fruit: Identifiable {
    let id: Int
    let title: String
}

struct MenuPickerDetailView: View {
    private static let fruits = ["Apple", "Banana", "Cherry", "Mango", "Pineapple", "Strawberry", "Watermelon"]

    @State private var selected = 0
    @State private var presentation = MenuPicker<Int>.PresentationStyle.automatic
    @State private var usesLongList = false
    @State private var repeatsTitles = false
    @State private var customFont = false
    @State private var isDisabled = false
    @State private var controlSize = ControlSize.regular
    @State private var reportedWidth: CGFloat = 0
    @Environment(\.designTheme) private var theme

    private var fruits: [Fruit] {
        let count = usesLongList ? 40 : Self.fruits.count
        return (0..<count).map { index in
            let name = Self.fruits[index % Self.fruits.count]
            let title = repeatsTitles || index < Self.fruits.count ? name : "\(name) \(index + 1)"
            return Fruit(id: index, title: title)
        }
    }

    var body: some View {
        let sampleTheme = DefaultTheme(typography: DefaultTypography(fontFamily: customFont ? "Menlo" : nil))

        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Controls") {
                ShowcasePicker("Presentation", selection: $presentation) {
                    Text("Automatic").tag(MenuPicker<Int>.PresentationStyle.automatic)
                    Text("Menu").tag(MenuPicker<Int>.PresentationStyle.menu)
                    Text("Wheel").tag(MenuPicker<Int>.PresentationStyle.wheel)
                }
                ShowcaseControlSizePicker(selection: $controlSize)
                Toggle("Long list", isOn: $usesLongList)
                Toggle("Repeated titles", isOn: $repeatsTitles)
                Toggle("Custom font family", isOn: $customFont)
                Toggle("Disable samples", isOn: $isDisabled)
                Text("Wheel presentation uses a native dropdown on macOS.")
            }

            ShowcaseSection("Single picker") {
                MenuPicker(
                    items: fruits, id: \.id, selection: $selected, title: \.title, preferredStyle: presentation,
                    onWidthChange: { reportedWidth = $0 }
                )
                .designTheme(sampleTheme)
                .disabled(isDisabled)
                .controlSize(controlSize)
                Text("Reported width: \(Int(reportedWidth)) points")
                    .designTextStyle(.secondary)
            }

            ShowcaseSection("Side by side") {
                HStack(spacing: theme.spacing.twoUnits) {
                    MenuPicker(
                        items: fruits, id: \.id, selection: $selected, title: \.title, preferredStyle: presentation)
                    MenuPicker(
                        items: 2020...2030, id: \.self, selection: .constant(2026), title: \.description,
                        preferredStyle: presentation)
                }
                .designTheme(sampleTheme)
                .disabled(isDisabled)
                .controlSize(controlSize)
            }
        }
        .onChange(of: usesLongList) { _, isLong in
            if !isLong, selected >= Self.fruits.count {
                selected = 0
            }
        }
    }
}

#Preview {
    ScrollView {
        MenuPickerDetailView()
            .padding()
    }
}
