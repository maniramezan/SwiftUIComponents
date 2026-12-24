---
name: swiftuicomponents
description: Use when integrating or reviewing SwiftUIComponents in a consuming SwiftUI app, choosing package products, applying a design theme, or replacing custom controls and hard-coded styling with package components and tokens.
---

# Integrate SwiftUIComponents

Check the consuming target’s imports, deployment target and resolved package version. Use the matching checkout’s `docs/ai-integration.md` for available components and `Sources/DesignSystem` for token definitions. Confirm signatures in that checkout before editing.

1. Locate the nearest theme injection. Reuse it. If there is none, apply `.designTheme(DefaultTheme())` once at the app or feature boundary. Keep custom brand values in the consumer’s theme.
2. Link `Components` for reusable controls and `DesignSystem` for direct token access. If several dynamic frameworks share the package, check the integration guide’s dynamic product guidance before linking. Keep `ComponentShowcase` in previews or examples.
3. Look for a matching component in the integration guide and inspect its showcase usage. Preserve the consumer’s state ownership, actions, accessibility identifiers and localization.
4. In custom views, read `@Environment(\.designTheme) private var theme`. Choose spacing, radius, stroke and minimum hit targets from `theme.spacing`, `theme.radius`, `theme.stroke` and `theme.controls.minimumHitTarget`. Use semantic colors and typography from the same theme.
5. Read `@Environment(\.accessibilityReduceMotion)` and pass the value to `theme.motion.animation(reducingMotion:)`. Scope animation to the changing value. Replace travel with a fade under Reduce Motion.

Build the consuming target. Check the affected screen with a nondefault theme, large text, both appearances and Reduce Motion. Verify that controls remain independently reachable and labels describe their actions. Report which configurations were actually exercised.
