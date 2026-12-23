import DesignSystem
import OSLog
import SwiftUI

/// A dropdown picker whose trigger is as wide as its widest option, so it keeps the same width
/// whichever option is selected.
///
/// The selection is the value that `id` reads from an item, and `title` is what the picker shows
/// for it. Items need no protocol conformance.
///
/// ```swift
/// enum Flavor: String, CaseIterable {
///     case vanilla, chocolate, strawberry
///     var title: String { rawValue.capitalized }
/// }
///
/// @State private var flavor: Flavor = .vanilla
///
/// MenuPicker(items: Flavor.allCases, id: \.self, selection: $flavor, title: \.title)
/// ```
///
/// Request a consistent presentation even when the item count changes:
///
/// ```swift
/// MenuPicker(items: years, id: \.number, selection: $year, title: \.name, preferredStyle: .menu)
/// MenuPicker(items: years, id: \.number, selection: $year, title: \.name, preferredStyle: .wheel)
/// ```
///
/// `.wheel` presents a wheel sheet on iOS and Mac Catalyst. On macOS it uses the dropdown.
///
/// The trigger uses `theme.typography.control`, so it follows the theme's font family and
/// Dynamic Type. On macOS it draws a filled field with up and down chevrons.
public struct MenuPicker<SelectionValue: Hashable>: View {

    /// Controls which presentation `MenuPicker` uses on iOS.
    public enum PresentationStyle: CaseIterable, Hashable, Sendable {
        /// Uses a native dropdown menu for short lists and falls back to a compact wheel sheet
        /// once the list exceeds an internal item-count threshold.
        case automatic
        /// Always uses the native dropdown menu, regardless of item count. Prefer this when a
        /// picker must visually and behaviorally match a sibling `MenuPicker` (e.g. a month and
        /// year picker shown side by side) so one doesn't silently diverge into a different
        /// presentation once its list happens to cross the automatic threshold.
        case menu
        /// Always uses a compact wheel sheet on iOS and Mac Catalyst, regardless of item count.
        /// macOS retains its dropdown because wheel pickers are unavailable there.
        case wheel
    }

    /// A caller mistake that the picker reports and works around.
    enum InputProblem: Hashable {
        case noItems
        case duplicateIDs
        case selectionNotInItems
    }

    nonisolated private static var longListThreshold: Int { 30 }

    nonisolated private static var logger: Logger {
        Logger(subsystem: "com.swiftuicomponents", category: "MenuPicker")
    }

    private let options: [MenuPickerOption<SelectionValue>]
    private let itemCount: Int
    private let preferredStyle: PresentationStyle
    private let onWidthChange: ((CGFloat) -> Void)?

    @Binding private var selection: SelectionValue

    /// Creates a dropdown picker over `items`.
    ///
    /// - Parameters:
    ///   - items: The items to offer, in display order. Should be non-empty. An empty collection
    ///     logs a fault and leaves the menu empty.
    ///   - id: The key path to each item's unique, stable selection value. An item that repeats an
    ///     earlier value is left out and logged as a fault.
    ///   - selection: The selected value. If no item has it, the trigger is blank, no option is
    ///     checked and a fault is logged.
    ///   - title: The key path to each item's already localized display title. Titles may repeat.
    ///   - preferredStyle: Which iOS presentation to use. Defaults to `.automatic`.
    ///   - onWidthChange: Optional callback that receives the trigger width when it is first laid
    ///     out and whenever it changes, so parents can react (e.g., switch layouts).
    public init<Data: RandomAccessCollection>(
        items: Data,
        id: KeyPath<Data.Element, SelectionValue>,
        selection: Binding<SelectionValue>,
        title: KeyPath<Data.Element, String>,
        preferredStyle: PresentationStyle = .automatic,
        onWidthChange: ((CGFloat) -> Void)? = nil
    ) {
        self.options = MenuPickerOption.unique(items, id: id, title: title)
        self.itemCount = items.count
        self._selection = selection
        self.preferredStyle = preferredStyle
        self.onWidthChange = onWidthChange
    }

    /// The SwiftUI body for the menu picker.
    public var body: some View {
        let selectedTitle = options.first { $0.id == selection }?.title

        Group {
            #if os(macOS)
                MenuPickerDropdown(options: options, selection: $selection, selectedTitle: selectedTitle)
            #else
                if Self.usesWheelSheet(for: preferredStyle, itemCount: options.count) {
                    MenuPickerWheel(options: options, selection: $selection, selectedTitle: selectedTitle)
                } else {
                    MenuPickerDropdown(options: options, selection: $selection, selectedTitle: selectedTitle)
                }
            #endif
        }
        .fixedSize(horizontal: true, vertical: false)
        .layoutPriority(1)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            guard width > 0 else { return }
            onWidthChange?(width)
        }
        .onChange(
            of: Self.inputProblems(options: options, itemCount: itemCount, selection: selection), initial: true
        ) { _, problems in
            for problem in problems {
                Self.logger.fault("MenuPicker input problem: \(String(describing: problem), privacy: .public)")
            }
        }
    }

    /// Lists the caller mistakes present in the picker's input.
    ///
    /// - Parameters:
    ///   - options: The options left after repeated values are removed.
    ///   - itemCount: The number of items the caller passed.
    ///   - selection: The bound selection.
    nonisolated static func inputProblems(
        options: [MenuPickerOption<SelectionValue>],
        itemCount: Int,
        selection: SelectionValue
    ) -> [InputProblem] {
        guard !options.isEmpty else { return [.noItems] }
        var problems: [InputProblem] = []
        if options.count < itemCount {
            problems.append(.duplicateIDs)
        }
        if !options.contains(where: { $0.id == selection }) {
            problems.append(.selectionNotInItems)
        }
        return problems
    }

    /// Determines whether the iOS picker should use its compact wheel sheet.
    nonisolated static func usesWheelSheet(
        for style: PresentationStyle,
        itemCount: Int
    ) -> Bool {
        switch style {
        case .automatic: itemCount > longListThreshold
        case .menu: false
        case .wheel: true
        }
    }
}

// MARK: - Preview

private struct PreviewHour {
    let value: Int
    var title: String { "\(value):00" }
}

#Preview {
    @Previewable @State var hour = 9
    let hours = (9...17).map { PreviewHour(value: $0) }
    PreviewContent { theme in
        VStack(spacing: theme.spacing.twoUnits) {
            MenuPicker(items: hours, id: \.value, selection: $hour, title: \.title)
            MenuPicker(items: hours, id: \.value, selection: $hour, title: \.title, preferredStyle: .wheel)
        }
        .padding(theme.spacing.twoUnits)
    }
}
