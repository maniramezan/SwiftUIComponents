import Components
import DesignSystem
import SwiftUI

/// Showcases ``CarouselBoard`` — a two-directional layout of heterogeneous
/// shelves. The demo uses ``CarouselBoardContent`` because the surrounding
/// detail screen already provides a vertical `ScrollView`.
struct CarouselBoardDetailView: View {

    fileprivate struct App: Identifiable {
        let id: Int
        let name: String
    }

    fileprivate struct Story: Identifiable {
        let id: Int
        let headline: String
    }

    private static let apps: [App] = (1...12).map { App(id: $0, name: "App \($0)") }
    private static let stories: [Story] = (1...12).map { Story(id: $0, headline: "Story \($0)") }

    @State private var title = "Featured"
    @State private var itemCount = 8
    @State private var spacing = 16.0
    @State private var snaps = true
    @State private var rows = 1
    @State private var rowHeight = 120.0
    @State private var showsCustomShelf = true
    @State private var showsAction = true
    @State private var largeTitle = false
    @State private var actionCount = 0
    @Environment(\.designTheme) private var theme

    private var snapping: CarouselSnapping { snaps ? .viewAligned : .free }
    private var actionLabel: String? { showsAction ? "See All" : nil }
    private var titleFont: Font? { largeTitle ? theme.typography.title : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Controls") {
                ShowcaseTextField("First shelf title", text: $title)
                Stepper("Items: \(itemCount)", value: $itemCount, in: 0...Self.apps.count)
                LabeledContent("Spacing") { Slider(value: $spacing, in: 0...40) }
                Toggle("Snap to items", isOn: $snaps)
                Stepper("Rows: \(rows)", value: $rows, in: 1...3)
                LabeledContent("Row height") { Slider(value: $rowHeight, in: 44...160) }
                Toggle("Custom shelf", isOn: $showsCustomShelf)
                Toggle("Header action", isOn: $showsAction)
                Toggle("Large title", isOn: $largeTitle)
                Text("Actions: \(actionCount)")
            }
            ShowcaseSection("Result") {
                CarouselBoardContent {
                    CarouselShelf(
                        title, shelfID: "featured", items: Array(Self.apps.prefix(itemCount)),
                        actionLabel: actionLabel, spacing: spacing, snapping: snapping,
                        onSeeAll: { actionCount += 1 }, rows: rows, rowHeight: rowHeight, titleFont: titleFont
                    ) { app in
                        CarouselBoardCard(title: app.name, height: rowHeight)
                    }
                    CarouselShelf(
                        "Ranked", items: Array(Self.stories.prefix(itemCount)), id: \.id,
                        actionLabel: actionLabel, sizing: .fixedWidth(theme.spacing.sixUnits * 3),
                        spacing: spacing, snapping: snapping,
                        onSeeAll: { actionCount += 1 }, rows: rows, rowHeight: rowHeight, titleFont: titleFont
                    ) { story, position in
                        CarouselBoardCard(title: "\(position + 1). \(story.headline)", height: rowHeight)
                    }
                    if showsCustomShelf {
                        CarouselShelf(
                            "Custom", actionLabel: actionLabel, onSeeAll: { actionCount += 1 }, titleFont: titleFont
                        ) {
                            CarouselBoardCard(title: "A fully custom shelf", height: rowHeight)
                                .padding(.horizontal, spacing)
                        }
                    }
                }
            }
        }
    }
}

private struct CarouselBoardCard: View {
    let title: String
    let height: CGFloat

    @Environment(\.designTheme) private var theme

    var body: some View {
        Text(title)
            .designTextStyle(.headline)
            .padding(theme.spacing.oneUnit)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                theme.colors.containerSecondary,
                in: .rect(cornerRadius: theme.radius.twoUnits, style: .continuous)
            )
    }
}

#Preview {
    ScrollView {
        CarouselBoardDetailView()
            .padding()
    }
}
