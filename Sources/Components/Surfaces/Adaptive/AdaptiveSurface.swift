import DesignSystem
import SwiftUI

/// Applies a glass effect on iOS/macOS 26+ or a material fallback. See
/// `designAdaptiveSurface(tint:interactive:cornerRadius:shape:fallbackBorderColor:fallbackBorderWidth:)`.
struct AdaptiveSurface: ViewModifier {
    let tint: Color?
    let interactive: Bool
    let cornerRadius: CGFloat?
    let shape: AdaptiveSurfaceShape
    let fallbackBorderColor: Color?
    let fallbackBorderWidth: CGFloat?
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.designTheme) private var theme

    @ViewBuilder
    func body(content: Content) -> some View {
        let radius = cornerRadius ?? theme.radius.oneAndHalfUnits
        let outline = shape.resolved(cornerRadius: radius)
        if #available(iOS 26, macOS 26, *),
            Self.usesLiquidGlass(
                supportsLiquidGlass: true,
                requiresCompatibility: Bundle.requiresDesignCompatibility,
                reduceTransparency: reduceTransparency
            )
        {
            content.glassEffect(buildGlass(), in: outline)
        } else {
            content
                .background(Self.fallbackMaterialStyle(reduceTransparency: reduceTransparency).material, in: outline)
                .overlay {
                    if let fallbackBorderColor {
                        outline.stroke(fallbackBorderColor, lineWidth: fallbackBorderWidth ?? theme.stroke.thin)
                    }
                }
        }
    }

    nonisolated static func usesLiquidGlass(
        supportsLiquidGlass: Bool, requiresCompatibility: Bool, reduceTransparency: Bool
    ) -> Bool {
        supportsLiquidGlass && !requiresCompatibility && !reduceTransparency
    }

    enum FallbackMaterialStyle {
        case regular
        case ultraThin

        var material: Material {
            switch self {
            case .regular: .regular
            case .ultraThin: .ultraThin
            }
        }
    }

    nonisolated static func fallbackMaterialStyle(reduceTransparency: Bool) -> FallbackMaterialStyle {
        reduceTransparency ? .regular : .ultraThin
    }

    @available(iOS 26, macOS 26, *)
    private func buildGlass() -> Glass {
        var glass = Glass.regular
        if let tint {
            glass = glass.tint(tint)
        }
        if interactive {
            glass = glass.interactive()
        }
        return glass
    }
}

public extension View {
    /// Applies an adaptive surface — glass on iOS/macOS 26+, `ultraThinMaterial` below.
    ///
    /// ```swift
    /// Text("Floating panel")
    ///     .padding()
    ///     .designAdaptiveSurface(tint: .blue.opacity(0.2), interactive: true)
    /// ```
    ///
    /// Choose a shared outline for compact controls, with an optional border on material fallbacks:
    ///
    /// ```swift
    /// Image(systemName: "chevron.forward")
    ///     .padding()
    ///     .designAdaptiveSurface(interactive: true, shape: .circle)
    /// Text("Option")
    ///     .padding()
    ///     .designAdaptiveSurface(shape: .capsule, fallbackBorderColor: .white)
    /// ```
    ///
    /// Reduce Transparency selects regular material and suppresses glass tint and interaction.
    /// When the `UIDesignRequiresCompatibility` Info.plist key is `true`, the material fallback
    /// is always used regardless of OS version.
    ///
    /// - Parameters:
    ///   - tint: Optional tint color applied to the glass effect on supported systems.
    ///   - interactive: Whether supported glass surfaces respond to pointer and press interaction.
    ///   - cornerRadius: Optional corner radius override; defaults to the active theme radius.
    ///   - shape: Surface outline. `cornerRadius` applies only to rounded rectangles.
    ///   - fallbackBorderColor: Optional outline drawn only over the material fallback.
    ///   - fallbackBorderWidth: Outline width; `nil` uses `theme.stroke.thin`.
    func designAdaptiveSurface(
        tint: Color? = nil,
        interactive: Bool = false,
        cornerRadius: CGFloat? = nil,
        shape: AdaptiveSurfaceShape = .roundedRectangle,
        fallbackBorderColor: Color? = nil,
        fallbackBorderWidth: CGFloat? = nil
    ) -> some View {
        modifier(
            AdaptiveSurface(
                tint: tint, interactive: interactive, cornerRadius: cornerRadius, shape: shape,
                fallbackBorderColor: fallbackBorderColor, fallbackBorderWidth: fallbackBorderWidth
            )
        )
    }
}

#Preview("Adaptive Surface") {
    PreviewContent { theme in
        VStack(spacing: theme.spacing.twoUnits) {
            Text("Default")
                .padding(theme.spacing.twoUnits)
                .designAdaptiveSurface()
            Text("With Tint")
                .padding(theme.spacing.twoUnits)
                .designAdaptiveSurface(tint: .blue.opacity(0.2))
            Text("Capsule")
                .padding(theme.spacing.twoUnits)
                .designAdaptiveSurface(shape: .capsule, fallbackBorderColor: theme.colors.textPrimary)
            Image(systemName: "chevron.forward")
                .padding(theme.spacing.twoUnits)
                .designAdaptiveSurface(interactive: true, shape: .circle)
            Text("Interactive")
                .padding(theme.spacing.twoUnits)
                .designAdaptiveSurface(interactive: true)
        }
        .padding(theme.spacing.twoUnits)
        .background(Color.teal.gradient)
    }
}
