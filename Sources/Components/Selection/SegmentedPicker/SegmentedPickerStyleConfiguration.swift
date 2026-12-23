import SwiftUI

/// The properties of a ``SegmentedPicker`` that a ``ThemeSegmentedPickerStyle`` draws around.
public struct SegmentedPickerStyleConfiguration {
    /// The picker's segments and selection indicator, already laid out.
    ///
    /// The view is a row when the segments fit and a horizontal scroll view when they overflow,
    /// so clip it to the shape of whatever background the style draws.
    public struct Content: View {
        let base: AnyView

        public var body: some View { base }
    }

    /// The picker's segments and selection indicator, already laid out.
    public let content: Content
}
