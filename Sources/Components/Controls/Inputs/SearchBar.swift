import DesignSystem
import SwiftUI

/// Reusable themed search field.
///
/// ```swift
/// @State private var query = ""
///
/// SearchBar(text: $query, placeholder: "Search components") {
///     performSearch()
/// }
/// ```
///
/// Focus it as you would a `TextField`, by applying SwiftUI's `focused(_:)` to the bar:
///
/// ```swift
/// @FocusState private var isSearching: Bool
///
/// SearchBar(text: $query)
///     .focused($isSearching)
/// ```
///
/// Give the text field a UI automation identifier with ``fieldAccessibilityIdentifier(_:)``
/// rather than `.accessibilityIdentifier(_:)` on the bar: SwiftUI passes an identifier set on a
/// container down to its children, so the search icon would carry it too and a lookup by
/// identifier would match two elements.
public struct SearchBar: View {
    @Binding private var text: String
    private let placeholder: String
    private let onSubmit: (() -> Void)?
    private(set) var fieldIdentifier: String?
    @FocusState private var isFieldFocused: Bool
    @Environment(\.designTheme) private var theme

    /// Creates a themed search bar.
    /// - Parameters:
    ///   - text: Two-way binding to the current search string.
    ///   - placeholder: Hint text shown when the field is empty. Defaults to the package's
    ///     localized "Search" string.
    ///   - onSubmit: Closure called when the user submits the search (e.g. taps Return).
    public init(
        text: Binding<String>,
        placeholder: String = String(localized: Strings.Search.placeholder),
        onSubmit: (() -> Void)? = nil
    ) {
        self._text = text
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
                .focused($isFieldFocused)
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
                        .frame(
                            minWidth: theme.controls.minimumHitTarget,
                            minHeight: theme.controls.minimumHitTarget
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(Strings.Search.clearButton))
            }
        }
        .padding(.horizontal, theme.spacing.oneAndHalfUnits)
        .frame(minHeight: theme.controls.minimumHitTarget)
        .designInputSurface()
        // The text field is only as tall as its text, so a tap anywhere else on the bar focuses it.
        .contentShape(Rectangle())
        .onTapGesture { isFieldFocused = true }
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
}

#Preview("Design Search Bar") {
    @Previewable @State var query = ""

    PreviewContent { theme in
        SearchBar(text: $query, placeholder: "Search components")
            .padding(theme.spacing.twoUnits)
    }
}
