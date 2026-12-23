/// Visual emphasis of a ``ThemeButton`` or ``ThemeButtonStyle``.
///
/// A variant changes only how a button looks. It is separate from SwiftUI's `ButtonRole`,
/// which describes what a button does.
public enum ThemeButtonVariant: Hashable, Sendable, CaseIterable {
    /// Prominent primary action, filled with the primary color.
    case primary
    /// Secondary action with outline treatment.
    case secondary
    /// Low-emphasis text action.
    case tertiary
    /// Destructive action, filled with the error color.
    case destructive
}
