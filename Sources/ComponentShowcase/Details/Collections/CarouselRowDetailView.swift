import Components
import DesignSystem
import SwiftUI

/// Showcases ``CarouselRow`` across its sizing, snapping, and row options.
struct CarouselRowDetailView: View {

    fileprivate struct Item: Identifiable {
        let id: Int
        let title: String
    }

    private enum Sizing: String, CaseIterable {
        case peek = "Peek"
        case fixedWidth = "Fixed width"
        case intrinsic = "Intrinsic"
    }

    private static let items: [Item] = (1...20).map { index in
        Item(id: index, title: index.isMultiple(of: 3) ? "A longer item \(index)" : "Item \(index)")
    }

    @State private var sizing = Sizing.peek
    @State private var count = 8
    @State private var visibleCount = 1
    @State private var peek = 32.0
    @State private var width = 120.0
    @State private var spacing = 16.0
    @State private var rows = 1
    @State private var rowHeight = 120.0
    @State private var snaps = true
    @State private var showsPosition = false
    @State private var isReversed = false
    @State private var isRightToLeft = false
    @Environment(\.designTheme) private var theme

    private var itemSizing: CarouselItemSizing {
        switch sizing {
        case .peek: .peek(visibleCount: visibleCount, peek: peek)
        case .fixedWidth: .fixedWidth(width)
        case .intrinsic: .fitContent
        }
    }

    private var items: [Item] {
        let items = Self.items.prefix(count)
        return isReversed ? items.reversed() : Array(items)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Result") {
                CarouselRow(
                    items, id: \.id, sizing: itemSizing, spacing: spacing,
                    snapping: snaps ? .viewAligned : .free, rows: rows, rowHeight: rowHeight
                ) { item, position in
                    CarouselRowDetailCard(
                        title: showsPosition ? "\(position): \(item.title)" : item.title, height: rowHeight)
                }
                .environment(\.layoutDirection, isRightToLeft ? .rightToLeft : .leftToRight)
            }
            ShowcaseSection("Sizing") {
                ShowcasePicker("Sizing", selection: $sizing) {
                    ForEach(Sizing.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                switch sizing {
                case .peek:
                    Stepper("Visible columns: \(visibleCount)", value: $visibleCount, in: 1...4)
                    LabeledContent("Peek") { Slider(value: $peek, in: 0...80) }
                case .fixedWidth:
                    LabeledContent("Item width") { Slider(value: $width, in: 44...240) }
                case .intrinsic:
                    EmptyView()
                }
                LabeledContent("Spacing") { Slider(value: $spacing, in: 0...40) }
                Stepper("Rows: \(rows)", value: $rows, in: 1...4)
                LabeledContent("Row height") { Slider(value: $rowHeight, in: 44...160) }
            }
            ShowcaseSection("Behavior") {
                Stepper("Items: \(count)", value: $count, in: 0...Self.items.count)
                Toggle("Snap to items", isOn: $snaps)
                Toggle("Show positions", isOn: $showsPosition)
                Toggle("Reverse items", isOn: $isReversed)
                Toggle("Right-to-Left", isOn: $isRightToLeft)
            }
        }
    }
}

private struct CarouselRowDetailCard: View {
    let title: String
    let height: CGFloat

    @Environment(\.designTheme) private var theme

    var body: some View {
        Text(title)
            .designTextStyle(.headline)
            .padding(.horizontal, theme.spacing.twoUnits)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                theme.colors.containerSecondary,
                in: .rect(cornerRadius: theme.radius.oneAndHalfUnits, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: theme.radius.oneAndHalfUnits, style: .continuous)
                    .strokeBorder(theme.colors.border, lineWidth: theme.stroke.hairline)
            }
    }
}

#Preview {
    ScrollView {
        CarouselRowDetailView()
            .padding()
    }
}
