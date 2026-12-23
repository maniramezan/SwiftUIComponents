import DesignSystem
import SwiftUI

/// A compact pill-shaped action button — short label, leading SF Symbol,
/// prominent fill — sized for chip rows and contextual action strips.
///
/// Tuned for "quick action" affordances (Translate, Simplify, Explain, etc.)
/// that sit alongside content rather than standing alone as a primary CTA.
/// Uses the theme's prominent button styling tinted with
/// `theme.colors.primary` and `theme.colors.onPrimary` for the label.
///
/// ```swift
/// HStack {
///     CompactActionButton(title: "Grammar", icon: "book") { explainGrammar() }
///     CompactActionButton(title: "Translate", icon: "globe") { translate() }
/// }
/// ```
///
/// Disable it with SwiftUI's `.disabled(_:)`: it then stops responding to taps,
/// reports the disabled state to assistive technologies, and takes on the standard
/// dimmed appearance. The disabled-state transition uses the theme motion for the
/// current Reduce Motion setting.
public struct CompactActionButton: View {

    private let title: String
    private let icon: String
    private let action: () -> Void
    @Environment(\.designTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
                .font(theme.typography.subheadlineMedium)
                .foregroundStyle(theme.colors.onPrimary)
                .padding(.horizontal, theme.spacing.oneAndHalfUnits)
                .padding(.vertical, theme.spacing.oneUnit)
                .frame(minHeight: theme.controls.minimumHitTarget)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .tint(theme.colors.primary)
        .animation(theme.motion.animation(reducingMotion: reduceMotion), value: isEnabled)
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
