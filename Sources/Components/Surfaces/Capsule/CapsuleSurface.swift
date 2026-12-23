import DesignSystem
import SwiftUI

/// Applies a themed capsule surface. See `designCapsuleSurface(isSelected:)`.
struct CapsuleSurface: ViewModifier {
    let isSelected: Bool
    @Environment(\.designTheme) private var theme

    func body(content: Content) -> some View {
        content
            .background(
                isSelected ? theme.colors.primary : theme.colors.containerSecondary, in: Capsule(style: .continuous)
            )
            .foregroundStyle(isSelected ? theme.colors.onPrimary : theme.colors.textPrimary)
    }
}

#Preview("Design Capsule Surface") {
    PreviewContent { theme in
        HStack(spacing: theme.spacing.oneUnit) {
            Text("Default")
                .padding(.horizontal, theme.spacing.twoUnits)
                .padding(.vertical, theme.spacing.oneUnit)
                .designCapsuleSurface()
            Text("Selected")
                .padding(.horizontal, theme.spacing.twoUnits)
                .padding(.vertical, theme.spacing.oneUnit)
                .designCapsuleSurface(isSelected: true)
        }
        .padding(theme.spacing.twoUnits)
    }
}
