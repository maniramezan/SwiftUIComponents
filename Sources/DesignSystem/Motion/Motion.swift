import SwiftUI

/// Animation tokens shared by components.
public protocol Motion: Sendable {
    /// Seconds for one full revolution in an orbiting component.
    var orbitalRevolutionDuration: TimeInterval { get }
    /// Animation for simple state changes, such as a color or opacity change.
    @MainActor var standardAnimation: Animation { get }
    /// Animation for content that travels between resting positions, such as a selection
    /// indicator moving to another segment.
    @MainActor var selectionAnimation: Animation { get }
    /// Shorter, simpler animation substituted for the others when the user has enabled the
    /// system **Reduce Motion** accessibility setting.
    @MainActor var reducedMotionAnimation: Animation { get }
}

public extension Motion {
    /// Twelve seconds per revolution when a theme does not override it.
    var orbitalRevolutionDuration: TimeInterval { 12 }

    /// A quick spring with a slight overshoot when a theme does not override it.
    @MainActor var selectionAnimation: Animation { .snappy(duration: 0.3) }

    /// A 0.15 s ease when a theme does not override it.
    @MainActor var reducedMotionAnimation: Animation { .easeInOut(duration: 0.15) }

    /// The animation for a simple state change under the current Reduce Motion setting:
    /// ``reducedMotionAnimation`` when `reducingMotion` is `true`, otherwise ``standardAnimation``.
    ///
    /// - Parameter reducingMotion: Whether the user has enabled **Reduce Motion**, read from
    ///   `@Environment(\.accessibilityReduceMotion)`.
    @MainActor func animation(reducingMotion: Bool) -> Animation {
        reducingMotion ? reducedMotionAnimation : standardAnimation
    }

    /// The animation for a moving selection under the current Reduce Motion setting:
    /// ``reducedMotionAnimation`` when `reducingMotion` is `true`, otherwise ``selectionAnimation``.
    ///
    /// Reduce Motion shortens the timing only. A component that slides an indicator should also
    /// replace the movement with a fade.
    ///
    /// - Parameter reducingMotion: Whether the user has enabled **Reduce Motion**, read from
    ///   `@Environment(\.accessibilityReduceMotion)`.
    @MainActor func selectionAnimation(reducingMotion: Bool) -> Animation {
        reducingMotion ? reducedMotionAnimation : selectionAnimation
    }
}

/// Default animation tokens.
public struct DefaultMotion: Motion {
    /// Seconds for one full revolution in an orbiting component.
    public let orbitalRevolutionDuration: TimeInterval
    /// Animation for simple state changes.
    public let standardAnimation: Animation
    /// Animation for content that travels between resting positions.
    public let selectionAnimation: Animation
    /// Animation substituted for the others under Reduce Motion.
    public let reducedMotionAnimation: Animation

    /// Creates animation tokens.
    ///
    /// - Parameters:
    ///   - orbitalRevolutionDuration: Seconds for one full revolution in an orbiting component.
    ///   - standardAnimation: Animation for simple state changes.
    ///   - selectionAnimation: Animation for content that travels between resting positions.
    ///   - reducedMotionAnimation: Animation substituted for the others under Reduce Motion.
    public init(
        orbitalRevolutionDuration: TimeInterval = 12,
        standardAnimation: Animation = .easeInOut(duration: 0.2),
        selectionAnimation: Animation = .snappy(duration: 0.3),
        reducedMotionAnimation: Animation = .easeInOut(duration: 0.15)
    ) {
        self.orbitalRevolutionDuration = orbitalRevolutionDuration
        self.standardAnimation = standardAnimation
        self.selectionAnimation = selectionAnimation
        self.reducedMotionAnimation = reducedMotionAnimation
    }
}
