import Foundation

/// Controls how the default ``TitledPageView`` title strip positions the
/// active page title.
public enum TitledPageTitleAlignment: Sendable, Hashable, CaseIterable {

    /// Preserves the title layout implied by ``PaginationStyle/peekDirection``.
    ///
    /// On ``TitledPageView/titleAlignment(_:)`` it defers to the inherited
    /// ``PaginationStyle/titleAlignment``.
    case automatic

    /// Aligns the active title to the leading edge and reveals part of the
    /// next page title on the trailing side.
    case leading

    /// Aligns the active title to the trailing side and reveals part of the
    /// previous page title on the leading side.
    case trailing

    /// Centers the active title and reveals part of the previous and next page
    /// titles on either side.
    case center

    /// Removes the default title strip entirely.
    case hidden
}
