import SwiftUI

/// The properties of one segment that a ``ThemeSegmentedPickerStyle`` draws.
public struct SegmentedPickerSegmentConfiguration {
    /// The segment's label, followed by its badge when it has one.
    public struct Label: View {
        let base: AnyView

        public var body: some View { base }
    }

    /// The segment's label, followed by its badge when it has one.
    public let label: Label
    /// Whether the segment is the picker's current selection.
    public let isSelected: Bool
    /// Whether the user is pressing the segment.
    public let isPressed: Bool
    /// Whether the segment itself can be selected. `false` for a segment marked with
    /// `segmentDisabled(_:)` and for one without a tag. A disabled picker does not change this
    /// value; a style reads that from `@Environment(\.isEnabled)` in `makeBody(configuration:)`.
    public let isEnabled: Bool
}
