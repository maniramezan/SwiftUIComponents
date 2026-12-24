import DesignSystem
import SwiftUI

/// The capsule track shared by the built-in segmented picker styles: a recessed fill, a hairline
/// border, and a clip that keeps scrolling segments inside the rounded ends. Dims with the picker
/// when the picker is disabled.
struct SegmentedPickerTrack: ViewModifier {
    @Environment(\.designTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content
            .background(theme.colors.controlTrack, in: Capsule(style: .continuous))
            .overlay {
                Capsule(style: .continuous)
                    .strokeBorder(theme.colors.border, lineWidth: theme.stroke.hairline)
                    .allowsHitTesting(false)
            }
            .clipShape(Capsule(style: .continuous))
            .opacity(theme.controls.opacity(isEnabled: isEnabled))
    }
}

/// The label treatment shared by the built-in segmented picker styles: the control font, a
/// foreground color, and the theme's pressed and disabled opacities.
struct SegmentedPickerSegmentAppearance: ViewModifier {
    let foreground: Color
    let isEnabled: Bool
    let isPressed: Bool

    @Environment(\.designTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .font(theme.typography.control)
            .foregroundStyle(foreground)
            .opacity(theme.controls.opacity(isEnabled: isEnabled, isPressed: isPressed))
            .animation(theme.motion.animation(reducingMotion: reduceMotion), value: isPressed)
    }
}
