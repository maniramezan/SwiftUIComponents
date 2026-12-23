import DesignSystem
import SwiftUI

/// A compact pill-shaped action button — short label, leading SF Symbol,
/// prominent fill — sized for chip rows and contextual action strips.
///
/// Tuned for "quick action" affordances (Translate, Simplify, Explain, etc.)
/// that sit alongside content rather than standing alone as a primary CTA.
/// Draws a capsule filled with `theme.colors.primary`, with the label in
/// `theme.colors.onPrimary`.
///
/// `controlSize(_:)` selects the height and insets from `theme.controls`. The touch area
/// never shrinks below `theme.controls.minimumHitTarget`.
///
/// ```swift
/// HStack {
///     CompactActionButton(title: "Grammar", icon: "book") { explainGrammar() }
///     CompactActionButton(title: "Translate", icon: "globe") { translate() }
/// }
/// ```
///
/// Disable it with SwiftUI's `.disabled(_:)`: it then stops responding to taps,
/// reports the disabled state to assistive technologies, and dims to
/// `theme.controls.disabledOpacity`. The disabled-state transition uses the theme motion for the
/// current Reduce Motion setting.
public struct CompactActionButton: View {

    private let title: String
    private let icon: String
    private let action: () -> Void

    /// Creates a compact action button.
    ///
    /// - Parameters:
    ///   - title: Button label text.
    ///   - icon: SF Symbol name shown leading the label.
    ///   - action: Closure invoked on tap.
    public init(title: String, icon: String, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
        }
        .buttonStyle(CompactActionButtonStyle())
    }
}

/// The capsule of a ``CompactActionButton``. The system's prominent style adds its own insets
/// around the label, so it cannot match `theme.controls`.
private struct CompactActionButtonStyle: ButtonStyle {
    @Environment(\.designTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let animation = theme.motion.animation(reducingMotion: reduceMotion)
        configuration.label
            .font(theme.typography.subheadlineMedium)
            .foregroundStyle(theme.colors.onPrimary)
            .designPillMetrics()
            .background(theme.colors.primary, in: Capsule(style: .continuous))
            .opacity(theme.controls.opacity(isEnabled: isEnabled, isPressed: configuration.isPressed))
            .animation(animation, value: isEnabled)
            .animation(animation, value: configuration.isPressed)
    }
}

#Preview("Compact action buttons") {
    PreviewContent { theme in
        HStack(spacing: theme.spacing.oneUnit) {
            CompactActionButton(title: "Grammar", icon: "book") {}
            CompactActionButton(title: "Simpler", icon: "lightbulb") {}
            CompactActionButton(title: "Translate", icon: "globe") {}
                .disabled(true)
        }
        .padding(theme.spacing.twoUnits)
    }
}
