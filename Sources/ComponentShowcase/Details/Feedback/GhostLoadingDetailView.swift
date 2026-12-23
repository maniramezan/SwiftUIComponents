import Components
import DesignSystem
import SwiftUI

struct GhostLoadingDetailView: View {
    @State private var width = 120.0
    @State private var height = 24.0
    @State private var radius = 8.0
    @State private var fillsWidth = false
    @Environment(\.designTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var sweepEnabled = true

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Block dimensions") {
                GhostLoadingBlock(width: fillsWidth ? nil : width, height: height, cornerRadius: radius)
                    .designGhostShimmer()
                    .environment(\.isGhostShimmerDisabled, !sweepEnabled)
                Toggle("Fill available width", isOn: $fillsWidth)
                LabeledContent("Width") { Slider(value: $width, in: 20...240) }
                LabeledContent("Height") { Slider(value: $height, in: 4...120) }
                LabeledContent("Corner radius") { Slider(value: $radius, in: 0...40) }
            }

            ShowcaseSection("Controls") {
                VStack(alignment: .leading, spacing: theme.spacing.oneUnit) {
                    Toggle("Sweep highlight", isOn: $sweepEnabled)
                        .toggleStyle(ThemeToggleStyle())
                    Text(
                        "The toggle drives `\\.isGhostShimmerDisabled` — the same environment "
                            + "value snapshot tests set to freeze the clock-driven sweep."
                    )
                    .designTextStyle(.secondary)
                    Text(
                        reduceMotion
                            ? "Reduce Motion is on — the sweep is suppressed regardless of the toggle."
                            : "Turn on Reduce Motion in system settings to see the sweep fall back to a static skeleton."
                    )
                    .designTextStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
                ShowcaseSection("Article card skeleton") {
                    VStack(alignment: .leading, spacing: theme.spacing.oneUnit) {
                        GhostLoadingBlock(width: 120, height: 12)
                        GhostLoadingBlock(height: 20)
                        GhostLoadingBlock(height: 16)
                        GhostLoadingBlock(width: 200, height: 16)
                        GhostLoadingBlock(height: 100, cornerRadius: theme.radius.oneAndHalfUnits)
                    }
                    .accessibilityLabel("Loading")
                }

                ShowcaseSection("Profile row skeleton") {
                    HStack(spacing: theme.spacing.oneAndHalfUnits) {
                        GhostLoadingBlock(
                            width: theme.spacing.sixUnits,
                            height: theme.spacing.sixUnits,
                            cornerRadius: theme.radius.threeUnits
                        )
                        VStack(alignment: .leading, spacing: theme.spacing.halfUnit) {
                            GhostLoadingBlock(width: 140, height: 14)
                            GhostLoadingBlock(width: 90, height: 12)
                        }
                    }
                    .accessibilityLabel("Loading")
                }
            }
            .designGhostShimmer()
            .environment(\.isGhostShimmerDisabled, !sweepEnabled)

            ShowcaseSection("Role tokens") {
                VStack(alignment: .leading, spacing: theme.spacing.oneUnit) {
                    RoleSwatch(name: "interactiveSubtle", color: theme.colors.interactiveSubtle)
                    RoleSwatch(name: "controlTrack", color: theme.colors.controlTrack)
                    RoleSwatch(name: "shimmerHighlight", color: theme.colors.shimmerHighlight)
                }
            }
        }
    }
}

/// A labelled colour chip for a single `ColorTheme` role token.
private struct RoleSwatch: View {
    let name: String
    let color: Color
    @Environment(\.designTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.oneUnit) {
            RoundedRectangle(cornerRadius: theme.radius.oneUnit, style: .continuous)
                .fill(color)
                .frame(width: theme.spacing.sixUnits, height: theme.spacing.fourUnits)
                .overlay {
                    RoundedRectangle(cornerRadius: theme.radius.oneUnit, style: .continuous)
                        .stroke(theme.colors.border, lineWidth: 1)
                }
            Text(name)
                .font(theme.typography.caption)
                .foregroundStyle(theme.colors.textSecondary)
        }
    }
}

#Preview {
    ScrollView {
        GhostLoadingDetailView()
            .padding()
    }
}
