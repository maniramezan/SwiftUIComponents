import Components
import DesignSystem
import SwiftUI

struct SearchBarDetailView: View {
    @State private var placeholder = "Search items"
    @FocusState private var isFocused: Bool
    @State private var submits = 0
    @State private var text = ""
    @Environment(\.designTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Controls") {
                ShowcaseTextField("Placeholder", text: $placeholder)
                Toggle("Focus search", isOn: Binding(get: { isFocused }, set: { isFocused = $0 }))
                Button("Fill sample text") { text = "SwiftUI" }
                Text("Submissions: \(submits)")
            }

            ShowcaseSection("Search bar") {
                SearchBar(text: $text, placeholder: placeholder, onSubmit: { submits += 1 })
                    .focused($isFocused)
            }
        }
    }
}

#Preview {
    ScrollView {
        SearchBarDetailView()
            .padding()
    }
}
