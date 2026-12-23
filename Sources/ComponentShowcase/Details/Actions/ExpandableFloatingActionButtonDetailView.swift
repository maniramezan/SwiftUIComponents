import Components
import DesignSystem
import SwiftUI

struct ExpandableFloatingActionButtonDetailView: View {
    @State private var trigger = FloatingActionShowcaseTrigger()
    @State private var direction = FloatingActionButtonDirection.up
    @State private var edge = HorizontalEdge.trailing
    @State private var isExpanded = false
    @State private var showsTitle = false
    @State private var showsItemTitles = true
    @State private var disabled = false
    @State private var disableFirstItem = false
    @State private var selectFirstItem = false
    @State private var collapsesOnSelection = true
    @State private var itemCount = 3
    @State private var longLabels = false
    @State private var rightToLeft = false
    @State private var width: Double = 320
    @State private var height: Double = 280
    @Environment(\.designTheme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let triggerLabel = trigger.label
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Playground") {
                Text(
                    "Tap the trigger to open the menu, then select an action. Selecting or pressing Escape "
                        + "returns focus to the trigger."
                )
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                ExpandableFloatingActionButton(
                    items: Array(FloatingActionShowcaseItem.samples.prefix(itemCount)),
                    isExpanded: $isExpanded,
                    direction: direction,
                    edge: edge,
                    showsTitle: showsTitle,
                    showsItemTitles: showsItemTitles,
                    collapsesOnSelection: collapsesOnSelection,
                    isItemDisabled: { disableFirstItem && $0.id == 0 },
                    isItemSelected: { selectFirstItem && $0.id == 0 },
                    onSelect: { trigger.selection = ($0.title, $0.symbol) }
                ) { _ in
                    Label(triggerLabel.title, systemImage: triggerLabel.symbol)
                } itemLabel: { item in
                    Label(
                        longLabels ? "\(item.title) with a longer descriptive label" : item.title,
                        systemImage: item.symbol
                    )
                }
                .frame(maxWidth: width)
                .frame(height: height)
                .environment(\.layoutDirection, rightToLeft ? .rightToLeft : .leftToRight)
                .disabled(disabled)
                Text("Last selection: \(trigger.selection?.title ?? "None")")
            }

            ShowcaseSection("Preview settings") {
                LabeledContent("Trigger title") {
                    TextField("Trigger title", text: $trigger.title)
                        .labelsHidden()
                }
                FloatingActionIconPicker(title: "Trigger icon", selection: $trigger.icon)
                Toggle("Show selected action on trigger", isOn: $trigger.showsSelectedAction)
                    .toggleStyle(ThemeToggleStyle())
                Text("Off keeps the configured title and icon. On shows the last selected menu item.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Picker("Direction", selection: $direction) {
                    Text("Up").tag(FloatingActionButtonDirection.up)
                    Text("Down").tag(FloatingActionButtonDirection.down)
                    Text("Leading").tag(FloatingActionButtonDirection.leading)
                    Text("Trailing").tag(FloatingActionButtonDirection.trailing)
                }
                Picker("Edge", selection: $edge) {
                    Text("Leading").tag(HorizontalEdge.leading)
                    Text("Trailing").tag(HorizontalEdge.trailing)
                }
                Text("Edge pins the main button for up and down. Leading and trailing directions ignore it.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Toggle("Expanded", isOn: $isExpanded).toggleStyle(ThemeToggleStyle())
                Toggle("Show trigger title", isOn: $showsTitle).toggleStyle(ThemeToggleStyle())
                Toggle("Show menu item titles", isOn: $showsItemTitles).toggleStyle(ThemeToggleStyle())
                Toggle("Collapse on selection", isOn: $collapsesOnSelection).toggleStyle(ThemeToggleStyle())
                Toggle("Disabled", isOn: $disabled).toggleStyle(ThemeToggleStyle())
                Toggle("Disable first action", isOn: $disableFirstItem).toggleStyle(ThemeToggleStyle())
                Toggle("Select first action", isOn: $selectFirstItem).toggleStyle(ThemeToggleStyle())
                Toggle("Long action labels", isOn: $longLabels).toggleStyle(ThemeToggleStyle())
                Toggle("Right-to-left layout", isOn: $rightToLeft).toggleStyle(ThemeToggleStyle())
                Text("System Reduce Motion: \(reduceMotion ? "On" : "Off")")
                Text("Change Reduce Motion in system Accessibility settings to preview opacity-only transitions.")
                Stepper("Menu item count: \(itemCount)", value: $itemCount, in: 0...8)
                Text("Sets the number of demo menu buttons. At zero, the main button is disabled.")
                    .foregroundStyle(.secondary)
                Text("Presentation width: \(Int(width))")
                Slider(value: $width, in: 180...600)
                Text("Presentation height: \(Int(height))")
                Slider(value: $height, in: 120...480)
            }
        }
    }
}

private struct FloatingActionShowcaseItem: Identifiable {
    let id: Int
    let title: String
    let symbol: String

    static let samples: [Self] = (0..<8).map {
        Self(id: $0, title: "Action \($0 + 1)", symbol: ["star", "square", "circle", "triangle"][$0 % 4])
    }
}

#Preview {
    ScrollView {
        ExpandableFloatingActionButtonDetailView()
    }
    .designTheme(DefaultTheme())
}
