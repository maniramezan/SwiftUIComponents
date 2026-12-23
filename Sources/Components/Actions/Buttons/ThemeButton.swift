import DesignSystem
import SwiftUI

/// Reusable button that follows the active design theme.
///
/// `ThemeButton` wraps SwiftUI's `Button` with ``ThemeButtonStyle`` and adds
/// a built-in loading state that a plain `ButtonStyle` cannot provide.
///
/// ```swift
/// ThemeButton("Save", isLoading: isSaving) {
///     Task { await save() }
/// }
///
/// ThemeButton("Delete", variant: .destructive) {
///     confirmDeletion()
/// }
/// ```
///

public struct ThemeButton<Label: View>: View {
    private let variant: ThemeButtonVariant
    private let isLoading: Bool
    private let action: () -> Void
    @ViewBuilder private let label: Label

    /// Creates a themed button.
    ///
    /// - Parameters:
    ///   - variant: The visual emphasis. Defaults to `.primary`.
    ///   - isLoading: Replaces the label with a spinner and disables the button.
    ///   - action: Invoked when the button is activated.
    ///   - label: Content displayed inside the button.
    public init(
        variant: ThemeButtonVariant = .primary,
        isLoading: Bool = false,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.variant = variant
        self.isLoading = isLoading
        self.action = action
        self.label = label()
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                label.opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.theme(variant))
        .disabled(isLoading)
        .accessibilityValue(isLoading ? Text(Strings.Button.loading) : Text(verbatim: ""))
    }
}

public extension ThemeButton where Label == Text {
    /// Creates a themed text button.
    ///
    /// - Parameters:
    ///   - title: Caller-localized title, rendered verbatim.
    ///   - variant: The visual emphasis. Defaults to `.primary`.
    ///   - isLoading: Replaces the title with a spinner and disables the button.
    ///   - action: Invoked when the button is activated.
    init(
        _ title: String,
        variant: ThemeButtonVariant = .primary,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.init(variant: variant, isLoading: isLoading, action: action) {
            Text(title)
        }
    }
}

#Preview("Design Buttons") {
    PreviewContent { theme in
        VStack(spacing: theme.spacing.oneAndHalfUnits) {
            ThemeButton("Primary") {}
            ThemeButton("Secondary", variant: .secondary) {}
            ThemeButton("Tertiary", variant: .tertiary) {}
            ThemeButton("Delete", variant: .destructive) {}
            ThemeButton("Loading", isLoading: true) {}
        }
        .padding(theme.spacing.twoUnits)
    }
}
