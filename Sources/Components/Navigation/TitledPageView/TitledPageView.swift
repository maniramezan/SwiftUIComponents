import DesignSystem
import SwiftUI

/// A themed, horizontally paged view with a synchronized title header.
///
/// `TitledPageView` renders each element of a collection as a full-width
/// page inside a paging `ScrollView`. Above the pages, a title strip shows the
/// current page's title and optionally peeks the adjacent pages' titles to
/// hint at lateral content. Swiping snaps to the nearest page; drag releases
/// below ~50 % of the page width snap back automatically. The component
/// supports right-to-left layouts, Dynamic Type, and VoiceOver
/// page-by-page navigation out of the box.
///
/// ## Swipe hint
///
/// Once per host app installation, `TitledPageView` plays a brief animation that peeks the
/// next page, signalling to users that the content is horizontally swipeable.
/// The hint fires automatically when there are two or more pages and the view
/// is on the first page. Completion is shared across instances and persists across app launches.
/// It is suppressed when Reduce Motion is enabled.
///
/// Configure or disable the hint with the `designSwipeHint(_:)` view modifier
/// and a ``TitledPageSwipeHintConfig`` value:
///
/// ```swift
/// TitledPageView(pages, selection: $selection, title: \.title) { page in
///     PageBody(page: page)
/// }
/// // opt out entirely
/// .designSwipeHint(.disabled)
/// // fire later
/// .designSwipeHint(.init(delay: 1.5))
/// // peek further
/// .designSwipeHint(.init(distance: 60))
/// ```
///
/// ## Theming
///
/// All visual defaults — fonts, colors, spacing, motion — resolve from the
/// active `Theme` injected through the environment. Use
/// ``PaginationStyle`` together with the `designPaginationStyle(_:)`
/// view modifier to override individual properties without redefining the
/// theme.
///
/// ## Observing page changes
///
/// `TitledPageView` has no dedicated `onPageChange` callback. Instead, the
/// `selection` binding is updated every time the active page changes — whether
/// from a swipe, a header-title tap, or programmatic navigation. Observe it
/// with SwiftUI's standard `.onChange(of:)` modifier:
///
/// ```swift
/// @State private var selectedID = 0
///
/// TitledPageView(pages, selection: $selectedID, title: \.title) { page in
///     PageBody(page: page)
/// }
/// .onChange(of: selectedID) { _, newID in
///     // React to the page change here.
///     print("Navigated to page", newID)
/// }
/// ```
///
/// ## Customizing the title and footer
///
/// ``titleAlignment(_:)`` and ``indicatorStyle(_:)`` adjust the default title strip and
/// page indicator. ``titleContent(_:)`` and ``footerContent(_:)`` replace them. The builders
/// receive a ``TitledPageViewContext``, which carries the current title, index, page count,
/// scroll progress, and an action that selects a page:
///
/// ```swift
/// TitledPageView(pages, selection: $selectedID, title: \.title) { page in
///     PageBody(page: page)
/// }
/// .titleContent { context in
///     Text(context.currentTitle)
/// }
/// .footerContent { context in
///     Button("Next") { context.selectPage(context.activeIndex + 1) }
/// }
/// ```
///
/// These four are methods of `TitledPageView`, so call them before any other view modifier.
///
/// ## Layout requirement
///
/// `TitledPageView` uses `containerRelativeFrame(.horizontal)` internally,
/// so it must be placed inside a parent that proposes a finite horizontal
/// width (a root view, a `VStack`, a sized container). Embedding inside an
/// `HStack` with intrinsic-width siblings can collapse the page width to 0.
public struct TitledPageView<Data, ID, PageContent, TitleContent, FooterContent>: View
where
    Data: RandomAccessCollection,
    ID: Hashable,
    PageContent: View,
    TitleContent: View,
    FooterContent: View
{

    // MARK: - Stored properties

    let collection: TitledPageCollection<Data.Element, ID>
    let content: (Data.Element) -> PageContent
    let customTitle: ((TitledPageViewContext<ID>) -> TitleContent)?
    let customFooter: ((TitledPageViewContext<ID>) -> FooterContent)?
    private(set) var alignment = TitledPageTitleAlignment.automatic
    private(set) var indicator = PaginationIndicatorStyle.dots

    @Binding var selection: ID

    @State private var scroll = TitledPageScrollState()

    // MARK: - Body

    /// The SwiftUI body for the paged view.
    public var body: some View {
        if !collection.entries.isEmpty {
            TitledPageViewPagedContent(
                collection: collection,
                titleAlignment: alignment,
                indicatorStyle: indicator,
                customTitle: customTitle,
                customFooter: customFooter,
                content: content,
                scroll: scroll,
                selection: $selection
            )
        }
    }
}

// MARK: - Initializers

public extension TitledPageView where TitleContent == EmptyView, FooterContent == EmptyView {

    /// Creates a paged view over a collection.
    ///
    /// - Parameters:
    ///   - pages: The page data. An empty collection renders nothing.
    ///   - selection: Two-way binding to the id of the currently visible page.
    ///     `TitledPageView` writes a new value through this binding whenever
    ///     the active page changes — on swipe, header-title tap, or
    ///     programmatic navigation. Observe page changes with
    ///     `.onChange(of: selection)`.
    ///   - id: KeyPath that yields a unique, stable id for each page.
    ///   - title: KeyPath that yields the display title for each page. The
    ///     title is shown in the header strip and used as the VoiceOver
    ///     label for each page.
    ///   - content: A view builder that produces the body for each page.
    init(
        _ pages: Data,
        selection: Binding<ID>,
        id: KeyPath<Data.Element, ID>,
        title: KeyPath<Data.Element, String>,
        @ViewBuilder content: @escaping (Data.Element) -> PageContent
    ) {
        self.init(
            collection: TitledPageCollection(pages, id: id, title: title),
            content: content,
            customTitle: nil,
            customFooter: nil,
            selection: selection
        )
    }

    /// Creates a paged view over a collection whose elements are
    /// `Identifiable`. The id is derived automatically.
    ///
    /// - Parameters:
    ///   - pages: The page data. An empty collection renders nothing.
    ///   - selection: Two-way binding to the id of the currently visible page.
    ///     `TitledPageView` writes a new value through this binding whenever
    ///     the active page changes. Observe page changes with
    ///     `.onChange(of: selection)`.
    ///   - title: KeyPath that yields the display title for each page. The
    ///     title is shown in the header strip and used as the VoiceOver
    ///     label for each page.
    ///   - content: A view builder that produces the body for each page.
    init(
        _ pages: Data,
        selection: Binding<ID>,
        title: KeyPath<Data.Element, String>,
        @ViewBuilder content: @escaping (Data.Element) -> PageContent
    ) where Data.Element: Identifiable, ID == Data.Element.ID {
        self.init(pages, selection: selection, id: \.id, title: title, content: content)
    }
}

// MARK: - Modifiers

public extension TitledPageView {

    /// Positions the default title strip.
    ///
    /// A value other than ``TitledPageTitleAlignment/automatic`` wins over
    /// ``PaginationStyle/titleAlignment`` from the environment. Has no effect once
    /// ``titleContent(_:)`` replaces the strip.
    ///
    /// - Parameter alignment: The alignment to use. `.automatic`, the default for a new view,
    ///   defers to the inherited style.
    func titleAlignment(_ alignment: TitledPageTitleAlignment) -> Self {
        var copy = self
        copy.alignment = alignment
        return copy
    }

    /// Chooses how — or whether — the page-position indicator is drawn below the pages.
    ///
    /// The indicator is omitted while there are fewer than two pages. Has no effect once
    /// ``footerContent(_:)`` replaces it.
    ///
    /// - Parameter style: The indicator to draw. A new view uses ``PaginationIndicatorStyle/dots``.
    func indicatorStyle(_ style: PaginationIndicatorStyle) -> Self {
        var copy = self
        copy.indicator = style
        return copy
    }

    /// Replaces the default title strip.
    ///
    /// Page titles remain the VoiceOver labels of their pages.
    ///
    /// - Parameter content: A view builder that receives the current page state. It runs again
    ///   whenever the scroll progress changes, so keep it inexpensive.
    func titleContent<NewTitle: View>(
        @ViewBuilder _ content: @escaping (TitledPageViewContext<ID>) -> NewTitle
    ) -> TitledPageView<Data, ID, PageContent, NewTitle, FooterContent> {
        .init(
            collection: collection, content: self.content, customTitle: content, customFooter: customFooter,
            alignment: alignment, indicator: indicator, selection: $selection
        )
    }

    /// Replaces the default page indicator.
    ///
    /// - Parameter content: A view builder that receives the current page state. It runs again
    ///   whenever the scroll progress changes, so keep it inexpensive.
    func footerContent<NewFooter: View>(
        @ViewBuilder _ content: @escaping (TitledPageViewContext<ID>) -> NewFooter
    ) -> TitledPageView<Data, ID, PageContent, TitleContent, NewFooter> {
        .init(
            collection: collection, content: self.content, customTitle: customTitle, customFooter: content,
            alignment: alignment, indicator: indicator, selection: $selection
        )
    }
}
