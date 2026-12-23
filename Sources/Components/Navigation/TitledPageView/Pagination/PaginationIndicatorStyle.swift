import Foundation

/// Visual treatment for the page-position indicator drawn by ``TitledPageView``.
public enum PaginationIndicatorStyle: Sendable, Hashable, CaseIterable {

    /// A row of small filled circles — the active page is drawn with the
    /// active tint and the others with the inactive tint. Tapping a dot
    /// animates the paged view to that page. Dots move closer together as pages
    /// are added; when they no longer fit, the row shows the dots around the
    /// active page, with a smaller dot at each end that hides more.
    case dots

    /// A thin horizontal track with a thumb that scrubs continuously as the
    /// user swipes between pages.
    case bar

    /// No indicator is drawn. Useful when a parent view manages page
    /// position chrome or when a single page is shown.
    case hidden
}
