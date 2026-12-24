import SwiftUI

/// The scroll position of one ``TitledPageView``, shared by its title, pages, and footer.
///
/// The position changes on every frame of a swipe. It lives in an observable object, instead of
/// view state, so a frame updates only the views that draw the position and never the pages.
@MainActor
@Observable
final class TitledPageScrollState {
    /// Position reported by the scroll view. Whole values are snapped pages.
    var pageProgress: CGFloat = 0
    /// Width of the paged view, or `0` before the first layout.
    var viewportWidth: CGFloat = 0
    /// Offset applied to the pages while the swipe hint plays, otherwise `0`.
    var hintOffset: CGFloat = 0
    /// Whether the swipe hint is playing.
    var isHintPlaying = false

    /// The position to draw, including the swipe hint so the title and indicator move with the pages.
    var progress: CGFloat {
        guard viewportWidth > 0 else { return pageProgress }
        return pageProgress - hintOffset / viewportWidth
    }
}
