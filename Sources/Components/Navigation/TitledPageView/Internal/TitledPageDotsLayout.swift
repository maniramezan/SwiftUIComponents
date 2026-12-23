import CoreGraphics

/// Decides which page dots to show in a given width, and how far apart.
struct TitledPageDotsLayout: Equatable, Sendable {

    /// The pages that get a dot.
    let pages: Range<Int>
    /// Distance between the centers of neighboring dots, and the width of each dot's tap target.
    let pitch: CGFloat
    private let count: Int

    /// Fits a dot for each page, or as many as possible centered on the active page.
    ///
    /// - Parameters:
    ///   - count: The number of pages.
    ///   - activeIndex: The active page. Always inside ``pages``.
    ///   - availableWidth: The width the dots must fit in. At least one dot is shown in any width.
    ///   - minimumPitch: The closest dots may get before some are left out.
    ///   - maximumPitch: The distance used when there is room to spare.
    init(
        count: Int, activeIndex: Int, availableWidth: CGFloat, minimumPitch: CGFloat, maximumPitch: CGFloat
    ) {
        self.count = count
        guard count > 0, minimumPitch > 0 else {
            pages = 0..<0
            pitch = 0
            return
        }
        let capacity = max(1, Int(min(availableWidth / minimumPitch, CGFloat(count))))
        let active = min(max(0, activeIndex), count - 1)
        let start = min(max(0, active - capacity / 2), count - capacity)
        pages = start..<(start + capacity)
        pitch = min(maximumPitch, max(0, availableWidth) / CGFloat(capacity))
    }

    /// Whether `page` has the last dot before pages that are left out.
    func hidesPages(beyond page: Int) -> Bool {
        (page == pages.lowerBound && page > 0) || (page == pages.upperBound - 1 && page < count - 1)
    }
}
