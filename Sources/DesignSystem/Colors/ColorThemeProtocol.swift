import SwiftUI

/// Semantic color tokens used by reusable components.
public protocol ColorTheme: Sendable {
    /// Primary screen background.
    @MainActor var background: Color { get }
    /// Standard container/card fill.
    @MainActor var container: Color { get }
    /// Secondary container fill for nested surfaces.
    @MainActor var containerSecondary: Color { get }
    /// Recessed fill behind a control's moving part, such as the track of a segmented control.
    @MainActor var controlTrack: Color { get }
    /// Primary brand/accent color for prominent actions.
    @MainActor var primary: Color { get }
    /// Foreground color placed on top of `primary`.
    @MainActor var onPrimary: Color { get }
    /// Primary readable text color.
    @MainActor var textPrimary: Color { get }
    /// Secondary readable text color.
    @MainActor var textSecondary: Color { get }
    /// Tertiary readable text color.
    @MainActor var textTertiary: Color { get }
    /// Standard border color.
    @MainActor var border: Color { get }
    /// Standard separator color.
    @MainActor var separator: Color { get }
    /// Destructive/error color.
    @MainActor var error: Color { get }
    /// Foreground color placed on top of `error`.
    @MainActor var onError: Color { get }
    /// Success color.
    @MainActor var success: Color { get }
    /// Warning color.
    @MainActor var warning: Color { get }
    /// Disabled fill or foreground color.
    @MainActor var disabled: Color { get }
    /// Tint used for drop shadows (typically combined with a low opacity at
    /// the call site, e.g. `theme.colors.shadow.opacity(0.15)`).
    @MainActor var shadow: Color { get }

    // MARK: Interactive tint

    /// Faint wash of `primary`, for a chip fill, a selected row, or any surface that
    /// should read as interactive without competing with a filled control.
    @MainActor var interactiveSubtle: Color { get }

    // MARK: Overlays

    /// Light foreground for content on imagery or another fill that keeps the same tone in
    /// light and dark, where `textPrimary` would invert into the background.
    @MainActor var onOverlay: Color { get }

    // MARK: Skeletons

    /// Highlight band swept across skeleton placeholders to read as in-progress.
    @MainActor var shimmerHighlight: Color { get }
}

public extension ColorTheme {
    /// Control track fill used when a custom theme does not override it.
    @MainActor var controlTrack: Color { containerSecondary }

    /// Shadow tint used when a custom theme does not override it.
    @MainActor var shadow: Color { .black }

    /// Faint wash of `primary` used when a custom theme does not override it.
    @MainActor var interactiveSubtle: Color { primary.opacity(0.15) }

    /// Foreground on imagery used when a custom theme does not override it.
    @MainActor var onOverlay: Color { .white }

    /// Skeleton highlight used when a custom theme does not override it.
    ///
    /// Derived from `shadow` so the sweep stays visible on a light surface; a theme whose
    /// skeletons sit on a dark surface should override this with a light tint.
    @MainActor var shimmerHighlight: Color { shadow.opacity(0.07) }
}
