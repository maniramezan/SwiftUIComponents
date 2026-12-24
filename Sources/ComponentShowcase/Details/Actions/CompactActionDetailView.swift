import Components
import DesignSystem
import SwiftUI

struct CompactActionDetailView: View {
    @State private var title = "Action"
    @State private var icon = "star"
    @State private var disabled = false
    @State private var controlSize = ControlSize.regular
    @State private var taps = 0
    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Settings") {
                ShowcaseTextField("Title", text: $title)
                ShowcaseTextField("System image", text: $icon)
                ShowcaseControlSizePicker(selection: $controlSize)
                Toggle("Disabled", isOn: $disabled)
            }

            ShowcaseSection("Single action") {
                CompactActionButton(title: title, icon: icon) { taps += 1 }
                    .disabled(disabled)
                Text("Actions: \(taps)")
            }

            ShowcaseSection("Action row") {
                FlowLayout(spacing: theme.spacing.oneUnit, lineSpacing: theme.spacing.oneUnit) {
                    ForEach(1...3, id: \.self) { number in
                        CompactActionButton(title: "\(title) \(number)", icon: icon) { taps += 1 }
                    }
                }
                .disabled(disabled)
            }
        }
        .controlSize(controlSize)
    }
}

#Preview {
    ScrollView {
        CompactActionDetailView()
            .padding()
    }
}
