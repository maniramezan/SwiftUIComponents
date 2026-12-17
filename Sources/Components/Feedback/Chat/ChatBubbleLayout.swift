import SwiftUI

/// Pure layout decisions shared by ``ChatBubble`` and its text conveniences.
///
/// Kept separate from the view so the direction rules can be unit-tested
/// directly, in the same spirit as `ScrollLayoutMath`.
enum ChatBubbleLayout {

    /// Resolves the physical side of a role to the row’s logical trailing edge.
    nonisolated static func hugsTrailingEdge(for role: ChatMessageRole, in direction: LayoutDirection) -> Bool {
        (role == .user) == (direction == .leftToRight)
    }

    /// The layout direction a bubble's body is laid out with.
    ///
    /// A caller rendering a right-to-left reply inside an otherwise
    /// left-to-right interface overrides this per bubble rather than
    /// mirroring the surrounding row — mirroring the row would flip which
    /// side of the screen each role lands on.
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
