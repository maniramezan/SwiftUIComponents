import DesignSystem
import SwiftUI

/// Reusable themed search field with optional focus binding.
///
/// ```swift
/// @State private var query = ""
///
/// SearchBar(text: $query, placeholder: "Search components") {
///     performSearch()
/// }
/// ```
///
/// Give the text field a UI automation identifier with ``fieldAccessibilityIdentifier(_:)``
/// rather than `.accessibilityIdentifier(_:)` on the bar: SwiftUI passes an identifier set on a
/// container down to its children, so the search icon would carry it too and a lookup by
/// identifier would match two elements.
public struct SearchBar: View {
    @Binding private var text: String
    @Binding private var externalFocus: Bool
    private let usesExternalFocus: Bool
    private let placeholder: String
    private let onSubmit: (() -> Void)?
    private(set) var fieldIdentifier: String?
    @FocusState private var internalFocus: Bool
    @Environment(\.designTheme) private var theme

    /// Creates a themed search bar.
    /// - Parameters:
    ///   - text: Two-way binding to the current search string.
    ///   - placeholder: Hint text shown when the field is empty. Defaults to the package's
    ///     localized "Search" string.
    ///   - isFocused: Optional external binding that mirrors the field's focus state.
    ///     Pass a binding to programmatically focus or blur the field.
    ///   - onSubmit: Closure called when the user submits the search (e.g. taps Return).
    public init(
        text: Binding<String>,
        placeholder: String = String(localized: Strings.Search.placeholder),
        isFocused: Binding<Bool>? = nil,
        onSubmit: (() -> Void)? = nil
    ) {
        self._text = text
        self._externalFocus = isFocused ?? .constant(false)
        self.usesExternalFocus = isFocused != nil
        self.placeholder = placeholder
        self.onSubmit = onSubmit
    }

    public var body: some View {
        HStack(spacing: theme.spacing.oneUnit) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(theme.colors.textSecondary)
                .accessibilityHidden(true)
            TextField(placeholder, text: $text)
                .font(theme.typography.field)
                .foregroundStyle(theme.colors.textPrimary)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .focused($internalFocus)
                .onSubmit { onSubmit?() }
                .modifier(
                    ControlAccessibilityModifier(accessibility: ControlAccessibility(identifier: fieldIdentifier))
                )
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(theme.colors.textTertiary)
                }
                .buttonStyle(.plain)
                .frame(minWidth: theme.controls.minimumHitTarget, minHeight: theme.controls.minimumHitTarget)
                .accessibilityLabel(Text(Strings.Search.clearButton))
            }
        }
        .padding(.horizontal, theme.spacing.oneAndHalfUnits)
        .frame(minHeight: theme.controls.minimumHitTarget)
        .designInputSurface()
        .onAppear(perform: syncFocus)
        .onChange(of: externalFocus) { _, _ in syncFocus() }
        .onChange(of: internalFocus) { _, isFocused in
            guard usesExternalFocus, externalFocus != isFocused else { return }
            externalFocus = isFocused
        }
    }

    /// Returns a copy whose text field carries the given UI automation identifier.
    ///
    /// The identifier is set on the text field alone, so it names the one element a UI test types
    /// into.
    ///
    /// - Parameter identifier: A stable identifier independent of localized text. `nil`
    ///   (the default) keeps the system identifier.
    public func fieldAccessibilityIdentifier(_ identifier: String?) -> Self {
        var copy = self
        copy.fieldIdentifier = identifier
        return copy
    }

    private func syncFocus() {
        guard usesExternalFocus, internalFocus != externalFocus else { return }
        internalFocus = externalFocus
    }
}

#Preview("Design Search Bar") {
    @Previewable @State var query = ""

    PreviewContent { theme in
        SearchBar(text: $query, placeholder: "Search components")
            .padding(theme.spacing.twoUnits)
    }
}
