import DesignSystem
import SwiftUI

/// The closed state of ``MenuPicker``: the selected title in a box as wide as the widest title.
struct MenuPickerTriggerLabel: View {
    let titles: [String]
    let selectedTitle: String?

    @Environment(\.designTheme) private var theme
    @Environment(\.controlSize) private var controlSize

    var body: some View {
        let metrics = theme.controls.metrics(for: controlSize)
        HStack(spacing: theme.spacing.oneUnit) {
            ZStack {
                // One hidden line per title, collapsed to no height, is as wide as the widest one.
                Text(verbatim: titles.joined(separator: "\n"))
                    .lineLimit(nil)
                    .fixedSize()
                    .frame(height: 0)
                    .hidden()
                Text(verbatim: selectedTitle ?? "")
                    .lineLimit(1)
            }
            #if os(macOS)
                Image(systemName: "chevron.up.chevron.down")
                    .accessibilityHidden(true)
            #endif
        }
        .font(theme.typography.control)
        .foregroundStyle(theme.colors.textPrimary)
        .padding(.horizontal, metrics.horizontalInset)
        .padding(.vertical, metrics.verticalInset)
        .frame(minWidth: metrics.height, minHeight: metrics.height)
        #if os(macOS)
            // macOS shows a pop-up button as a filled field; a bare title would not read as one.
            .background(theme.colors.containerSecondary, in: .rect(cornerRadius: theme.spacing.oneUnit))
        #endif
        .contentShape(MinimumHitRegion(shape: Rectangle(), minimum: theme.controls.minimumHitTarget))
    }
}
