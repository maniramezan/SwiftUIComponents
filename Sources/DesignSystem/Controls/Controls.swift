import SwiftUI

/// Sizing and interaction-state tokens shared by interactive components.
///
/// ```swift
/// @Environment(\.designTheme) private var theme
/// @Environment(\.controlSize) private var controlSize
///
/// var body: some View {
///     let metrics = theme.controls.metrics(for: controlSize)
///     label
///         .padding(.horizontal, metrics.horizontalInset)
///         .padding(.vertical, metrics.verticalInset)
///         .frame(minHeight: metrics.height)
/// }
/// ```
public protocol Controls: Sendable {
    /// Smallest side of the area that responds to touch, in points. Independent of the visual
    /// height in ``metrics(for:)``.
    var minimumHitTarget: CGFloat { get }
    /// Opacity of an enabled control while it is held down.
    var pressedOpacity: Double { get }
    /// Opacity of a disabled control.
    var disabledOpacity: Double { get }

    /// Returns the visual dimensions of a control.
    ///
    /// - Parameter controlSize: The size read from `@Environment(\.controlSize)`.
    func metrics(for controlSize: ControlSize) -> ControlMetrics
}

public extension Controls {
    /// The opacity for a control's current state. Disabled wins over pressed.
    ///
    /// - Parameters:
    ///   - isEnabled: Whether the control accepts interaction.
    ///   - isPressed: Whether the control is held down. Defaults to `false`.
    /// - Returns: ``disabledOpacity``, ``pressedOpacity``, or `1`.
    func opacity(isEnabled: Bool, isPressed: Bool = false) -> Double {
        guard isEnabled else { return disabledOpacity }
        return isPressed ? pressedOpacity : 1
    }
}

/// Default control tokens for shared components.
public struct DefaultControls: Controls {
    /// Smallest side of the area that responds to touch, in points.
    public let minimumHitTarget: CGFloat
    /// Opacity of an enabled control while it is held down.
    public let pressedOpacity: Double
    /// Opacity of a disabled control.
    public let disabledOpacity: Double
    private let mini: ControlMetrics
    private let small: ControlMetrics
    private let regular: ControlMetrics
    private let large: ControlMetrics
    private let extraLarge: ControlMetrics

    /// Creates control tokens. Defaults follow the 4/8-point grid.
    ///
    /// - Parameters:
    ///   - minimumHitTarget: Smallest interactive side, in points.
    ///   - pressedOpacity: Opacity while held down.
    ///   - disabledOpacity: Opacity while disabled.
    ///   - mini: Dimensions for `ControlSize.mini`.
    ///   - small: Dimensions for `ControlSize.small`.
    ///   - regular: Dimensions for `ControlSize.regular`, the SwiftUI default.
    ///   - large: Dimensions for `ControlSize.large`.
    ///   - extraLarge: Dimensions for `ControlSize.extraLarge`.
    public init(
        minimumHitTarget: CGFloat = 44,
        pressedOpacity: Double = 0.82,
        disabledOpacity: Double = 0.45,
        mini: ControlMetrics = ControlMetrics(height: 24, horizontalInset: 8, verticalInset: 2),
        small: ControlMetrics = ControlMetrics(height: 32, horizontalInset: 12, verticalInset: 4),
        regular: ControlMetrics = ControlMetrics(height: 44, horizontalInset: 16, verticalInset: 8),
        large: ControlMetrics = ControlMetrics(height: 52, horizontalInset: 20, verticalInset: 12),
        extraLarge: ControlMetrics = ControlMetrics(height: 60, horizontalInset: 24, verticalInset: 16)
    ) {
        self.minimumHitTarget = minimumHitTarget
        self.pressedOpacity = pressedOpacity
        self.disabledOpacity = disabledOpacity
        self.mini = mini
        self.small = small
        self.regular = regular
        self.large = large
        self.extraLarge = extraLarge
    }

    /// Returns the dimensions configured for `controlSize`. A size this package does not know
    /// resolves to the regular dimensions.
    ///
    /// - Parameter controlSize: The size read from `@Environment(\.controlSize)`.
    public func metrics(for controlSize: ControlSize) -> ControlMetrics {
        switch controlSize {
        case .mini: mini
        case .small: small
        case .regular: regular
        case .large: large
        case .extraLarge: extraLarge
        @unknown default: regular
        }
    }
}
