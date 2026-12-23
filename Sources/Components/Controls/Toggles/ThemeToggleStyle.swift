import DesignSystem
import SwiftUI

/// Toggle style that uses the active design theme for colors and sizing.
///
/// ```swift
/// Toggle("Enable notifications", isOn: $isEnabled)
///     .toggleStyle(ThemeToggleStyle())
/// ```
///
/// A toggle over several sources whose values differ is drawn mixed, with the thumb in the
/// middle of the track, and turns every source on when activated.
///
/// ```swift
/// Toggle("All items", sources: $items, isOn: \.isOn)
///     .toggleStyle(ThemeToggleStyle())
/// ```
public struct ThemeToggleStyle: ToggleStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.designTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Creates a themed toggle style.
    public init() {}

    /// Builds the toggle control from the given configuration.
    ///
    /// - Parameter configuration: The label and binding provided by the `Toggle`.
    public func makeBody(configuration: Configuration) -> some View {
        let state = ThemeToggleState(isOn: configuration.isOn, isMixed: configuration.isMixed)
        Button {
            configuration.isOn = state.valueAfterActivation
        } label: {
            HStack(spacing: theme.spacing.oneAndHalfUnits) {
                configuration.label
                    .font(theme.typography.body)
                    .foregroundStyle(theme.colors.textPrimary)
                Spacer(minLength: theme.spacing.oneUnit)
                ThemeToggleCapsule(state: state)
            }
        }
        .buttonStyle(.plain)
        .animation(theme.motion.animation(reducingMotion: reduceMotion), value: state)
        .opacity(theme.controls.opacity(isEnabled: isEnabled))
        .accessibilityRepresentation {
            if configuration.isMixed {
                // Two sources that disagree are how the system toggle describes a mixed value.
                Toggle(sources: [configuration.$isOn, .constant(!configuration.isOn)], isOn: \.self) {
                    configuration.label
                }
            } else {
                Toggle(isOn: configuration.$isOn) {
                    configuration.label
                }
            }
        }
    }
}

/// What a ``ThemeToggleStyle`` toggle shows.
enum ThemeToggleState: Equatable {
    case off
    case on
    case mixed

    init(isOn: Bool, isMixed: Bool) {
        self = isMixed ? .mixed : isOn ? .on : .off
    }

    /// The value to write when the toggle is activated. A mixed toggle turns everything on,
    /// as the system toggle does.
    var valueAfterActivation: Bool {
        self != .on
    }

    var thumbAlignment: Alignment {
        switch self {
        case .off: .leading
        case .on: .trailing
        case .mixed: .center
        }
    }
}

/// The pill-shaped track and thumb for a ``ThemeToggleStyle`` toggle.
///
/// A dedicated `View` type — rather than an inline `@ViewBuilder` method —
/// so SwiftUI can diff and update it independently of the surrounding label.
private struct ThemeToggleCapsule: View {
    let state: ThemeToggleState

    @Environment(\.designTheme) private var theme

    var body: some View {
        // The track mimics the native platform toggle's ~51×31pt footprint.
        // Height matches `fourUnits` on the 4/8pt scale exactly; width has no
        // single matching token, so it's expressed as `sixUnits + halfUnit`
        // (48 + 4 = 52pt) to keep it theme-derived rather than a bare literal.
        RoundedRectangle(cornerRadius: theme.radius.pill, style: .continuous)
            .fill(state == .off ? theme.colors.containerSecondary : theme.colors.primary)
            .frame(width: theme.spacing.sixUnits + theme.spacing.halfUnit, height: theme.spacing.fourUnits)
            .overlay(alignment: state.thumbAlignment) {
                Circle()
                    // `onPrimary` is only sure to stand out from `primary`, which fills the track while on.
                    .fill(state == .off ? theme.colors.onOverlay : theme.colors.onPrimary)
                    .shadow(
                        color: theme.colors.shadow.opacity(0.18),
                        radius: theme.stroke.thin,
                        y: theme.stroke.thin
                    )
                    .padding(theme.spacing.halfUnit)
            }
    }
}

#Preview("Design Toggle") {
    @Previewable @State var isEnabled = true
    @Previewable @State var items = [true, false]

    PreviewContent { theme in
        VStack(spacing: theme.spacing.oneUnit) {
            Toggle("Enable notifications", isOn: $isEnabled)
            Toggle(sources: $items, isOn: \.self) { Text("All items") }
        }
        .toggleStyle(ThemeToggleStyle())
        .padding(theme.spacing.twoUnits)
    }
}
