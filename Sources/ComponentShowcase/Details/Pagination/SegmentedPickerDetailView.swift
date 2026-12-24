import Components
import DesignSystem
import SwiftUI

struct SegmentedPickerDetailView: View {
    @State private var style = SegmentedPickerShowcaseStyle.automatic
    @State private var sizing = SegmentedPickerSizing.intrinsic
    @State private var overflow = SegmentedPickerOverflow.scroll
    @State private var controlSize = ControlSize.regular
    @State private var segmentCount = 4
    @State private var showsBadges = false
    @State private var disablesSecondSegment = false
    @State private var isDisabled = false
    @State private var isRightToLeft = false
    @State private var selection = 0
    @State private var optionalSelection: Int?

    @Environment(\.designTheme) private var theme
    @Environment(\.layoutDirection) private var ambientLayoutDirection

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.twoUnits) {
            ShowcaseSection("Configuration") {
                ShowcasePicker("Style", selection: $style) {
                    ForEach(SegmentedPickerShowcaseStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                ShowcasePicker("Sizing", selection: $sizing) {
                    ForEach(SegmentedPickerSizing.allCases, id: \.self) { Text(String(describing: $0)).tag($0) }
                }
                ShowcasePicker("Overflow", selection: $overflow) {
                    ForEach(SegmentedPickerOverflow.allCases, id: \.self) { Text(String(describing: $0)).tag($0) }
                }
                ShowcaseControlSizePicker(selection: $controlSize)
                Stepper(
                    "Segments: \(segmentCount)", value: $segmentCount,
                    in: 0...SegmentedPickerShowcaseSegments.titles.count)
                Toggle("Badges", isOn: $showsBadges)
                Toggle("Disable the second segment", isOn: $disablesSecondSegment)
                Toggle("Disable the pickers", isOn: $isDisabled)
                Toggle("Right-to-left layout", isOn: $isRightToLeft)
            }

            VStack(alignment: .leading, spacing: 0) {
                ShowcaseSection("Text labels") {
                    SegmentedPicker(selection: $selection) {
                        SegmentedPickerShowcaseSegments(
                            count: segmentCount, showsIcons: false, showsBadges: showsBadges,
                            disablesSecondSegment: disablesSecondSegment)
                    }
                    .accessibilityLabel("Text labels")
                    SegmentedPickerShowcaseCaption(selection: selection)
                }

                ShowcaseSection("Icon and text labels") {
                    SegmentedPicker(selection: $selection) {
                        SegmentedPickerShowcaseSegments(
                            count: segmentCount, showsIcons: true, showsBadges: showsBadges,
                            disablesSecondSegment: disablesSecondSegment)
                    }
                    .accessibilityLabel("Icon and text labels")
                    SegmentedPickerShowcaseCaption(selection: selection)
                }

                ShowcaseSection("Optional selection") {
                    SegmentedPicker(selection: $optionalSelection) {
                        SegmentedPickerShowcaseSegments(
                            count: segmentCount, showsIcons: false, showsBadges: showsBadges,
                            disablesSecondSegment: disablesSecondSegment)
                    }
                    .accessibilityLabel("Optional selection")
                    SegmentedPickerShowcaseCaption(selection: optionalSelection)
                    Button("Clear selection") { optionalSelection = nil }
                        .buttonStyle(ThemeButtonStyle(variant: .tertiary))
                }

                ShowcaseSection("Native SwiftUI picker") {
                    Picker("Native SwiftUI picker", selection: $selection) {
                        ForEach(0..<segmentCount, id: \.self) { index in
                            Text(SegmentedPickerShowcaseSegments.titles[index]).tag(index)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    Text(
                        """
                        Shares its selection with the pickers above and follows segment count, control size, \
                        the disabled state and layout direction. It has no style, sizing, overflow, badge or \
                        per-segment disabling to compare.
                        """
                    )
                    .designTextStyle(.caption)
                }
            }
            .modifier(SegmentedPickerShowcaseStyleModifier(style: style))
            .segmentedPickerSizing(sizing)
            .segmentedPickerOverflow(overflow)
            .controlSize(controlSize)
            .disabled(isDisabled)
            .environment(\.layoutDirection, isRightToLeft ? .rightToLeft : ambientLayoutDirection)
        }
    }
}

// MARK: - Supporting views

/// The first `count` sample segments, tagged with their index.
private struct SegmentedPickerShowcaseSegments: View {
    static let titles = [
        "All", "Recent", "Favorites", "Archived", "Shared", "Drafts", "Pinned", "Scheduled", "Flagged", "Unread",
        "Assigned to me", "Everything else",
    ]
    static let systemImages = [
        "tray.full", "clock", "star", "archivebox", "person.2", "doc", "pin", "calendar", "flag", "envelope.badge",
        "person.crop.circle", "ellipsis.circle",
    ]
    static let badges: [Int: SegmentBadge] = [0: .count(3), 1: .dot, 2: .count(128), 3: .text("Beta")]

    let count: Int
    let showsIcons: Bool
    let showsBadges: Bool
    let disablesSecondSegment: Bool

    var body: some View {
        ForEach(0..<min(count, Self.titles.count), id: \.self) { index in
            SegmentedPickerShowcaseLabel(
                title: Self.titles[index], systemImage: showsIcons ? Self.systemImages[index] : nil
            )
            .tag(index)
            .segmentBadge(showsBadges ? Self.badges[index] : nil)
            .segmentDisabled(disablesSecondSegment && index == 1)
        }
    }
}

private struct SegmentedPickerShowcaseLabel: View {
    let title: String
    let systemImage: String?

    var body: some View {
        if let systemImage {
            Label(title, systemImage: systemImage)
        } else {
            Text(title)
        }
    }
}

private struct SegmentedPickerShowcaseCaption: View {
    let selection: Int?

    var body: some View {
        Text("Selected: \(title)")
            .designTextStyle(.caption)
    }

    private var title: String {
        guard let selection else { return "none" }
        guard SegmentedPickerShowcaseSegments.titles.indices.contains(selection) else { return "not a segment" }
        return SegmentedPickerShowcaseSegments.titles[selection]
    }
}

// MARK: - Styles

private enum SegmentedPickerShowcaseStyle: String, CaseIterable {
    case automatic = "Automatic"
    case prominent = "Prominent"
    case underline = "Custom (underline)"
}

private struct SegmentedPickerShowcaseStyleModifier: ViewModifier {
    let style: SegmentedPickerShowcaseStyle

    func body(content: Content) -> some View {
        switch style {
        case .automatic: content.segmentedPickerStyle(.automatic)
        case .prominent: content.segmentedPickerStyle(.prominent)
        case .underline: content.segmentedPickerStyle(UnderlineSegmentedPickerStyle())
        }
    }
}

/// A custom style written against the public protocol: no track, and a bar under the selection.
private struct UnderlineSegmentedPickerStyle: ThemeSegmentedPickerStyle {
    @Environment(\.designTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.content
            .overlay(alignment: .bottom) {
                ThemeDivider()
            }
            .opacity(theme.controls.opacity(isEnabled: isEnabled))
    }

    func makeIndicator() -> some View {
        Capsule(style: .continuous)
            .fill(theme.colors.primary)
            .frame(height: theme.stroke.thick)
            .frame(maxHeight: .infinity, alignment: .bottom)
    }

    func makeSegment(configuration: SegmentConfiguration) -> some View {
        configuration.label
            .font(theme.typography.control)
            .foregroundStyle(configuration.isSelected ? theme.colors.primary : theme.colors.textSecondary)
            .opacity(theme.controls.opacity(isEnabled: configuration.isEnabled, isPressed: configuration.isPressed))
    }
}

#Preview {
    ScrollView {
        SegmentedPickerDetailView()
            .padding()
    }
}
