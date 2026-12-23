import Components
import DesignSystem
import SwiftUI

/// Showcase page for `.toast(...)`.
///
/// Owns its `ScrollView` (see `ShowcaseComponent.ownsScrollView`) so the toast
/// overlays attach to the visible detail pane rather than to the bottom of the
/// full scroll content, which is off-screen until the user scrolls to it.
struct ToastDetailView: View {
    @Environment(\.designTheme) private var theme

    @State private var message = "Message"
    @State private var role = 0
    @State private var top = false
    @State private var seconds = 3.0
    @State private var action = false
    @State private var customIcon = false
    @State private var playground = false
    @State private var showBottom = false
    @State private var showTop = false
    @State private var showPersistent = false
    @State private var undoCount = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
                ShowcaseSection("Playground") {
                    ShowcaseTextField("Message", text: $message)
                    ShowcasePicker("Role", selection: $role) {
                        Text("Information").tag(0)
                        Text("Success").tag(1)
                        Text("Warning").tag(2)
                        Text("Error").tag(3)
                    }
                    Toggle("Top edge", isOn: $top)
                    Toggle("Action makes the toast persistent", isOn: $action)
                    Toggle("Custom icon", isOn: $customIcon)
                    LabeledContent("Duration") { Slider(value: $seconds, in: 1...10) }
                    Button("Present") { playground = true }
                }

                ShowcaseSection("Roles") {
                    VStack(spacing: theme.spacing.oneUnit) {
                        ToastView("New version available", role: .info)
                        ToastView("Saved to your library", role: .success)
                        ToastView("Battery is low", role: .warning)
                        ToastView("Upload failed", role: .error, systemImage: "wifi.slash")
                    }
                }

                ShowcaseSection("With action") {
                    ToastView("Item deleted", role: .info, action: .init("Undo") {})
                }

                ShowcaseSection("Presentation") {
                    VStack(spacing: theme.spacing.oneUnit) {
                        ThemeButton("Show bottom toast (auto-dismiss)") { showBottom = true }
                        ThemeButton("Show top toast (auto-dismiss)", variant: .secondary) { showTop = true }
                        ThemeButton("Show persistent toast with Undo", variant: .secondary) { showPersistent = true }
                        Text("Undo tapped \(undoCount) time(s)")
                            .designTextStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        // Applied outside the ScrollView so the overlays anchor to the visible
        // detail pane instead of the bottom of the scroll content.
        .toast(
            message, role: [ToastRole.info, .success, .warning, .error][role],
            systemImage: customIcon ? "star" : nil, isPresented: $playground,
            edge: top ? .top : .bottom, duration: .seconds(seconds),
            action: action ? ToastAction("Action", handler: { undoCount += 1 }) : nil
        )
        .toast("Saved to your library", role: .success, isPresented: $showBottom)
        .toast("New version available", role: .info, isPresented: $showTop, edge: .top)
        .toast(
            "Item deleted",
            role: .warning,
            isPresented: $showPersistent,
            duration: nil,
            action: .init("Undo") { undoCount += 1 }
        )
    }
}

#Preview {
    ToastDetailView()
}
