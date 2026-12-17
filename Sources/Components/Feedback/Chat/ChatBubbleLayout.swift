import SwiftUI

/// Pure layout decisions shared by ``ChatBubble`` and its text conveniences.
///
/// Kept separate from the view so the direction rules can be unit-tested
/// directly, in the same spirit as `ScrollLayoutMath`.
enum ChatBubbleLayout {

    /// The layout direction a bubble's body is laid out with.
    ///
    /// - Parameters:
    ///   - override: The caller's per-bubble content direction, if any.
    ///   - ambient: The layout direction inherited from the environment.
    /// - Returns: `override` when the caller supplied one, otherwise `ambient`.
    nonisolated static func contentDirection(
        override: LayoutDirection?,
        ambient: LayoutDirection
    ) -> LayoutDirection {
        override ?? ambient
    }
}
