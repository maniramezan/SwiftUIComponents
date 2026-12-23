import DesignSystem
import SwiftUI

/// Button style used by `ThemeButton` and native SwiftUI buttons.
///
/// `controlSize(_:)` selects the height and insets from `theme.controls`. The touch area
/// never shrinks below `theme.controls.minimumHitTarget`.
///
/// ```swift
/// Button("Continue") { next() }
///     .buttonStyle(ThemeButtonStyle(role: .secondary))
/// ```
public struct ThemeButtonStyle: ButtonStyle {
    private let role: ThemeButtonRole
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.controlSize) private var controlSize
    @Environment(\.designTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a themed button style.
    public init(role: ThemeButtonRole = .primary) {
        self.role = role
    }

    public func makeBody(configuration: Configuration) -> some View {
        let metrics = theme.controls.metrics(for: controlSize)
        configuration.label
            .font(theme.typography.button)
            .foregroundStyle(foregroundColor)
            .padding(.horizontal, metrics.horizontalInset)
            .padding(.vertical, metrics.verticalInset)
            .frame(minHeight: metrics.height)
            .background(
                backgroundColor, in: RoundedRectangle(cornerRadius: theme.radius.oneAndHalfUnits, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: theme.radius.oneAndHalfUnits, style: .continuous)
                    .strokeBorder(borderColor, lineWidth: borderWidth)
            }
            .contentShape(MinimumHitRegion(shape: Rectangle(), minimum: theme.controls.minimumHitTarget))
            .opacity(theme.controls.opacity(isEnabled: isEnabled, isPressed: configuration.isPressed))
            .animation(theme.motion.animation(reducingMotion: reduceMotion), value: configuration.isPressed)
    }
}

private extension ThemeButtonStyle {
    @MainActor var backgroundColor: Color {
        switch role {
        case .primary:
            theme.colors.primary
        case .secondary:
            Color.clear
        case .tertiary:
            Color.clear
        case .destructive:
            theme.colors.error
        }
    }

    @MainActor var foregroundColor: Color {
        switch role {
        case .primary:
            theme.colors.onPrimary
        case .secondary, .tertiary:
            theme.colors.primary
        case .destructive:
            theme.colors.onError
        }
    }

    @MainActor var borderColor: Color {
        switch role {
        case .secondary:
            theme.colors.primary
        case .primary, .tertiary, .destructive:
            Color.clear
        }
    }

    var borderWidth: CGFloat {
        role == .secondary ? theme.stroke.thin : 0
    }
}
