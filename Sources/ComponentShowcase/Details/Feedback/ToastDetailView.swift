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
    @State private var role = ToastRole.info
    @State private var top = false
    @State private var seconds = 3.0
    @State private var action = false
    @State private var customIcon = false
    @State private var isPresented = false
    @State private var undoCount = 0
    @State private var replacements = 0

    private var toastAction: ToastAction? {
        action ? ToastAction("Undo") { undoCount += 1 } : nil
    }

    private var systemImage: String? {
        customIcon ? "star" : nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
                ShowcaseSection("Controls") {
                    ShowcaseTextField("Message", text: $message)
                    ShowcasePicker("Role", selection: $role) {
                        Text("Information").tag(ToastRole.info)
                        Text("Success").tag(ToastRole.success)
                        Text("Warning").tag(ToastRole.warning)
                        Text("Error").tag(ToastRole.error)
                    }
                    Toggle("Top edge", isOn: $top)
                    Toggle("Action makes the toast persistent", isOn: $action)
                    Toggle("Custom icon", isOn: $customIcon)
                    LabeledContent("Duration") { Slider(value: $seconds, in: 1...10) }
                }

                ShowcaseSection("Card") {
                    ToastView(message, role: role, systemImage: systemImage, action: toastAction)
                }

                ShowcaseSection("Presentation") {
                    VStack(spacing: theme.spacing.oneUnit) {
                        ThemeButton("Present") { isPresented = true }
                        ThemeButton("Replace the message", variant: .secondary) {
                            replacements += 1
                            message = "Replacement \(replacements)"
                            isPresented = true
                        }
                        Text("Replacing a visible toast restarts its timer and announces the new message.")
                            .designTextStyle(.secondary)
                        Text("Undo tapped \(undoCount) time(s)")
                            .designTextStyle(.secondary)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        // Applied outside the ScrollView so the overlay anchors to the visible
        // detail pane instead of the bottom of the scroll content.
        .toast(
            message, role: role, systemImage: systemImage, isPresented: $isPresented,
            edge: top ? .top : .bottom, duration: .seconds(seconds), action: toastAction
        )
    }
}

#Preview {
    ToastDetailView()
}
