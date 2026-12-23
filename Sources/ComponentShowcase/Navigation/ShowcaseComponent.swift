import Foundation

/// A registered component entry shown in the showcase sidebar.
enum ShowcaseComponent: String, CaseIterable, Identifiable {

    // MARK: - Actions
    case buttons = "Buttons"
    case compactAction = "Compact Action Button"
    case floatingAction = "Floating Action Button"
    case expandableFloatingAction = "Expandable Floating Action Button"
    case toolbarButtons = "Toolbar Buttons"

    // MARK: - Controls
    case searchBar = "Search Bar"
    case toggle = "Toggle"
    case menuPicker = "Menu Picker"
    case selectionList = "Selection List"
    case pillChips = "Pill Chips"
    case textInputField = "Text Input Field"
    case numericInput = "Numeric Input"
    case questionnaire = "Questionnaire"

    // MARK: - Display
    case badges = "Badges"
    case textStyles = "Text Styles"
    case listRow = "List Row"
    case divider = "Divider"
    case avatar = "Avatar"
    case cachedAsyncImage = "Cached Image"
    case sectionHeader = "Section Header"

    // MARK: - Surfaces
    case orbitingSphere = "Orbiting Sphere"
    case surfaces = "Surfaces"
    case adaptiveSurface = "Adaptive Surface"
    case selectableCard = "Selectable Card"
    case flipCard = "Flip Card"
    case containers = "Containers"

    // MARK: - Feedback
    case errorBanner = "Error Banner"
    case errorSection = "Error Section"
    case loading = "Loading"
    case ghostLoading = "Ghost Loading"
    case emptyState = "Empty State"
    case toast = "Toast"
    case progress = "Progress"
    case asyncContent = "Async Content"

    // MARK: - Pagination
    case pagedView = "Paged View"
    case segmentedPicker = "Segmented Picker"

    // MARK: - Chat
    case chat = "Chat"
    case chatComposer = "Chat Composer"

    // MARK: - Collections
    case carouselRow = "Carousel Row"
    case carouselBoard = "Shelves"

    var id: String { rawValue }

    /// Filters component and group names while preserving sidebar section and item order.
    nonisolated static func groups(matching searchText: String) -> [(title: String, items: [ShowcaseComponent])] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = allCases.filter { component in
            query.isEmpty
                || component.rawValue.localizedStandardContains(query)
                || component.group.localizedStandardContains(query)
        }
        let groupedMatches = Dictionary(grouping: matches, by: \.group)
        let order = ["Actions", "Controls", "Display", "Surfaces", "Feedback", "Pagination", "Chat", "Collections"]
        return order.compactMap { title in
            guard let items = groupedMatches[title] else { return nil }
            return (title: title, items: items)
        }
    }

    var systemImage: String {
        switch self {
        case .buttons: return "button.programmable"
        case .compactAction: return "circle.grid.2x1.fill"
        case .floatingAction: return "plus.circle.fill"
        case .expandableFloatingAction: return "ellipsis.circle.fill"
        case .toolbarButtons: return "menubar.rectangle"
        case .searchBar: return "magnifyingglass"
        case .toggle: return "switch.2"
        case .menuPicker: return "list.bullet"
        case .selectionList: return "checklist"
        case .pillChips: return "capsule.fill"
        case .textInputField: return "character.cursor.ibeam"
        case .numericInput: return "number"
        case .questionnaire: return "list.number"
        case .segmentedPicker: return "rectangle.split.3x1.fill"
        case .badges: return "seal.fill"
        case .textStyles: return "textformat"
        case .listRow: return "list.bullet.rectangle"
        case .divider: return "line.horizontal.3"
        case .cachedAsyncImage: return "photo"
        case .avatar: return "person.crop.circle"
        case .sectionHeader: return "text.justify.leading"
        case .orbitingSphere: return "circle.hexagongrid"
        case .surfaces: return "square.on.square"
        case .adaptiveSurface: return "square.stack.3d.up"
        case .selectableCard: return "checkmark.square"
        case .flipCard: return "rectangle.portrait.rotate"
        case .containers: return "rectangle.on.rectangle"
        case .errorBanner: return "exclamationmark.triangle"
        case .errorSection: return "xmark.octagon"
        case .loading: return "arrow.2.circlepath"
        case .ghostLoading: return "rectangle.dashed"
        case .emptyState: return "tray"
        case .toast: return "bell.badge.fill"
        case .progress: return "chart.bar.fill"
        case .asyncContent: return "arrow.triangle.2.circlepath"
        case .pagedView: return "rectangle.split.3x1"
        case .chat: return "bubble.left.and.bubble.right"
        case .chatComposer: return "mic.circle"
        case .carouselRow: return "rectangle.portrait.on.rectangle.portrait"
        case .carouselBoard: return "rectangle.grid.1x2"
        }
    }

    /// Logical grouping label used as a section header in the sidebar.
    var group: String {
        switch self {
        case .buttons, .compactAction, .floatingAction, .expandableFloatingAction, .toolbarButtons:
            return "Actions"
        case .searchBar, .toggle, .menuPicker, .selectionList, .pillChips, .textInputField, .numericInput,
            .questionnaire:
            return "Controls"
        case .badges, .textStyles, .listRow, .divider, .avatar, .sectionHeader, .cachedAsyncImage:
            return "Display"
        case .orbitingSphere, .surfaces, .adaptiveSurface, .selectableCard, .flipCard, .containers:
            return "Surfaces"
        case .errorBanner, .errorSection, .loading, .ghostLoading, .emptyState, .toast, .progress, .asyncContent:
            return "Feedback"
        case .pagedView, .segmentedPicker:
            return "Pagination"
        case .chat, .chatComposer:
            return "Chat"
        case .carouselRow, .carouselBoard:
            return "Collections"
        }
    }

    /// `true` for a full-page experience (e.g. the chat playground) that
    /// should occupy the whole detail pane instead of the padded
    /// `ScrollView` every other component's static reference content uses.
    var fillsDetailPane: Bool {
        self == .chat
    }

    /// `true` when the page supplies its own `ScrollView` instead of being
    /// wrapped in the shared one.
    ///
    /// Pages that attach overlays to the visible pane (e.g. `.toast`) need this:
    /// inside the shared scroll content an edge-anchored overlay lands at the
    /// edge of the full content height, which can be off-screen.
    var ownsScrollView: Bool {
        fillsDetailPane || self == .toast
    }
}
