import Components
import DesignSystem
import SwiftUI

struct ToggleDetailView: View {
    @State private var isOn = true
    @State private var isDisabled = false
    @State private var items = [true, false].map { ToggleDetailItem(isOn: $0) }
    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Controls") {
                Toggle("Disable samples", isOn: $isDisabled)
            }
            ShowcaseSection("Single value") {
                Toggle("Enable notifications", isOn: $isOn)
                    .toggleStyle(ThemeToggleStyle())
                    .disabled(isDisabled)
            }
            ShowcaseSection("Mixed values") {
                VStack(spacing: theme.spacing.oneUnit) {
                    Toggle(sources: $items, isOn: \.isOn) { Text("All items") }
                    ForEach($items) { $item in
                        Toggle("Item", isOn: $item.isOn)
                    }
                }
                .toggleStyle(ThemeToggleStyle())
                .disabled(isDisabled)
            }
        }
    }
}

/// One source of the mixed-value toggle.
private struct ToggleDetailItem: Identifiable {
    let id = UUID()
    var isOn: Bool
}

#Preview {
    ScrollView {
        ToggleDetailView()
            .padding()
    }
}
