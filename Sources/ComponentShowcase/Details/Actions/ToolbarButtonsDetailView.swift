import Components
import DesignSystem
import SwiftUI

/// Showcases ``DismissToolbarButton`` and ``ConfirmToolbarButton`` in the toolbar of a sheet.
struct ToolbarButtonsDetailView: View {

    @State private var isSheetPresented = false
    @State private var systemImage = "checkmark"
    @State private var confirmLabel = "Save"
    @State private var isConfirmDisabled = false
    @State private var dismissHint = "Discards changes"
    @State private var confirmHint = "Saves changes"
    @State private var identifierPrefix = "sheet"
    @State private var lastAction = "None"
    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Result") {
                Button("Show sheet") { isSheetPresented = true }
                    .buttonStyle(.bordered)
                Text("Last action: \(lastAction)")
                    .designTextStyle(.secondary)
            }
            ShowcaseSection("Confirm button") {
                ShowcasePicker("Icon", selection: $systemImage) {
                    ForEach(["checkmark", "plus", "paperplane"], id: \.self) { name in
                        Label(name, systemImage: name).tag(name)
                    }
                }
                ShowcaseTextField("Accessibility label", text: $confirmLabel)
                Toggle("Disabled", isOn: $isConfirmDisabled)
            }
            ShowcaseSection("Accessibility") {
                ShowcaseTextField("Dismiss hint", text: $dismissHint)
                ShowcaseTextField("Confirm hint", text: $confirmHint)
                ShowcaseTextField("Identifier prefix", text: $identifierPrefix)
            }
        }
        .sheet(isPresented: $isSheetPresented) {
            NavigationStack {
                Text("The buttons sit in this sheet's toolbar.")
                    .designTextStyle(.body)
                    .padding(theme.spacing.threeUnits)
                    .navigationTitle("Sheet")
                    .toolbar {
                        DismissToolbarButton { finish(with: "Dismiss") }
                            .accessibilityIdentifier(identifier("dismiss"))
                            .accessibilityHint(dismissHint.isEmpty ? nil : dismissHint)
                        ConfirmToolbarButton(
                            systemImage: systemImage,
                            accessibilityLabel: confirmLabel,
                            isDisabled: isConfirmDisabled
                        ) { finish(with: "Confirm") }
                        .accessibilityIdentifier(identifier("confirm"))
                        .accessibilityHint(confirmHint.isEmpty ? nil : confirmHint)
                    }
            }
        }
    }

    private func identifier(_ name: String) -> String? {
        identifierPrefix.isEmpty ? nil : "\(identifierPrefix).\(name)"
    }

    private func finish(with action: String) {
        lastAction = action
        isSheetPresented = false
    }
}

#Preview {
    ScrollView {
        ToolbarButtonsDetailView()
            .padding()
    }
}
