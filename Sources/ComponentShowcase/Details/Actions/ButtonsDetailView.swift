import Components
import DesignSystem
import SwiftUI

struct ButtonsDetailView: View {
    @State private var title = "Action"
    @State private var variant = ThemeButtonVariant.primary
    @State private var disabled = false
    @State private var prominent = false
    @State private var isLoading = false
    @State private var controlSize = ControlSize.regular
    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Settings") {
                ShowcaseTextField("Title", text: $title)
                ShowcasePicker("Variant", selection: $variant) {
                    ForEach(ThemeButtonVariant.allCases, id: \.self) { variant in
                        Text(Self.title(for: variant)).tag(variant)
                    }
                }
                ShowcaseControlSizePicker(selection: $controlSize)
                Toggle("Disabled", isOn: $disabled)
                Toggle("Loading (ThemeButton)", isOn: $isLoading)
                Toggle("Prominent (adaptive style)", isOn: $prominent)
            }

            ShowcaseSection("ThemeButton") {
                ThemeButton(title, variant: variant, isLoading: isLoading) {}
                    .disabled(disabled)
                    .controlSize(controlSize)
            }

            ShowcaseSection("Native button with the theme style") {
                Button(title) {}
                    .buttonStyle(.theme(variant))
                    .disabled(disabled)
                    .controlSize(controlSize)
            }

            ShowcaseSection("Native button with the adaptive style") {
                Button(title) {}
                    .designAdaptiveButtonStyle(prominent: prominent)
                    .disabled(disabled)
                    .controlSize(controlSize)
            }
        }
    }

    private static func title(for variant: ThemeButtonVariant) -> String {
        switch variant {
        case .primary: "Primary"
        case .secondary: "Secondary"
        case .tertiary: "Tertiary"
        case .destructive: "Destructive"
        }
    }
}

#Preview {
    ScrollView {
        ButtonsDetailView()
            .padding()
    }
}
