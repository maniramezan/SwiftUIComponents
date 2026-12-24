import DesignSystem
import SwiftUI

/// A horizontal control that selects one value from a row of segments.
///
/// Declare the segments as views and give each one the value it selects with `tag(_:)`, as with
/// SwiftUI's `Picker`. Any view can be a label:
///
/// ```swift
/// @State private var filter = Filter.all
///
/// SegmentedPicker(selection: $filter) {
///     Text("All").tag(Filter.all)
///     Label("Recent", systemImage: "clock").tag(Filter.recent)
///     ForEach(categories) { category in
///         Text(category.title).tag(Filter.category(category.id))
///     }
/// }
/// ```
///
/// A `ForEach` tags each of its views with the element's identity, so an explicit tag is needed
/// only where that identity is not the value to select.
///
/// ### Selection
/// The segment whose tag equals `selection` is selected. When no tag matches, no segment is
/// selected and the picker logs a fault. To start with nothing selected on purpose, bind an
/// optional value; `nil` then matches no segment and is not reported. Tapping the selected
/// segment writes nothing, and scrolling never changes the selection.
///
/// ### Configuration
/// The picker reads its configuration from the environment, so a modifier on a container
/// applies to every picker inside it and the nearest modifier wins:
///
/// ```swift
/// SegmentedPicker(selection: $folder) {
///     Text("Inbox").tag(Folder.inbox).segmentBadge(.count(unreadCount))
///     Text("Archive").tag(Folder.archive).segmentDisabled(isOffline)
/// }
/// .segmentedPickerStyle(.prominent)
/// .segmentedPickerSizing(.equal)
/// .segmentedPickerOverflow(.truncate)
/// .controlSize(.small)
/// ```
///
/// - `segmentedPickerStyle(_:)` chooses a ``ThemeSegmentedPickerStyle``: `.automatic` or
///   `.prominent`, or your own.
/// - `segmentedPickerSizing(_:)` chooses a ``SegmentedPickerSizing``. The default, `.intrinsic`,
///   makes the picker as wide as its labels.
/// - `segmentedPickerOverflow(_:)` chooses a ``SegmentedPickerOverflow``. The default, `.scroll`,
///   scrolls segments that do not fit and fades the clipped ends.
/// - `controlSize(_:)` selects the height and insets from `theme.controls`. A compact picker draws
///   shorter while each segment still asks for a touch area `theme.controls.minimumHitTarget`
///   tall; a scrolling picker limits touches to its own bounds.
/// - `segmentBadge(_:)` and `segmentDisabled(_:)` apply to a single segment. `disabled(_:)` on the
///   picker disables all of them.
///
/// ### Accessibility
/// Each segment is a button that VoiceOver reads with its own label, its badge as the value, and
/// the selected trait. Give an image-only label an `accessibilityLabel(_:)`, and give the picker
/// one to name the group. With keyboard focus on a segment, the arrow keys move the selection
/// to the next segment that can be selected. Under Reduce Motion the indicator fades between
/// segments instead of sliding.
public struct SegmentedPicker<SelectionValue: Hashable, Content: View>: View {
    @Binding private var selection: SelectionValue
    private let content: Content

    /// Creates a segmented picker.
    ///
    /// - Parameters:
    ///   - selection: The selected value. Bind an optional value to allow no selection.
    ///   - content: The segments, each tagged with the value it selects. A segment without a tag
    ///     of the selection's type is shown disabled and logged as a fault.
    public init(selection: Binding<SelectionValue>, @ViewBuilder content: () -> Content) {
        self._selection = selection
        self.content = content()
    }

    public var body: some View {
        Group(subviews: content) { subviews in
            SegmentedPickerStyleResolver(
                selection: $selection,
                segments: subviews.map { SegmentedPickerSegment<SelectionValue>($0) }
            )
        }
    }
}

// MARK: - Preview

#Preview("Segmented Picker") {
    @Previewable @State var selection = 2
    @Previewable @State var optionalSelection: Int?

    PreviewContent { theme in
        VStack(alignment: .leading, spacing: theme.spacing.threeUnits) {
            SegmentedPicker(selection: $selection) {
                ForEach(1...4, id: \.self) { index in
                    Text("Item \(index)").tag(index)
                }
            }

            SegmentedPicker(selection: $selection) {
                Text("Item 1").tag(1).segmentBadge(.count(128))
                Text("Item 2").tag(2).segmentBadge(.dot)
                Text("Item 3").tag(3).segmentDisabled()
            }
            .segmentedPickerStyle(.prominent)
            .segmentedPickerSizing(.equal)

            SegmentedPicker(selection: $optionalSelection) {
                ForEach(1...12, id: \.self) { index in
                    Text("Segment \(index)").tag(index)
                }
            }
            .controlSize(.small)
        }
        .padding(theme.spacing.twoUnits)
    }
}
