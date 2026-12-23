# Theming and control sizing

Rebrand the components with a theme, and size them with SwiftUI's `controlSize(_:)`.

## Overview

A ``Theme`` groups seven sets of tokens: ``Theme/spacing``, ``Theme/radius``, ``Theme/stroke``,
``Theme/controls``, ``Theme/motion``, ``Theme/colors`` and ``Theme/typography``. Components read
the theme from the environment, so one modifier near the root restyles everything below it.

```swift
ContentView()
    .designTheme(DefaultTheme())
```

A hierarchy without the modifier uses ``DefaultTheme``. A nearer `designTheme(_:)` replaces the
theme for its subtree.

## Override only what differs

Every parameter of ``DefaultTheme`` has a default, so pass just the groups you change.

```swift
let theme = DefaultTheme(
    controls: DefaultControls(
        small: ControlMetrics(height: 36, horizontalInset: 12, verticalInset: 6)
    ),
    motion: DefaultMotion(selectionAnimation: .bouncy),
    typography: DefaultTypography(fontFamily: "Avenir Next")
)
```

For a brand palette, conform your own type to ``ColorTheme``. Its interactive, overlay, shadow,
skeleton and control-track colors have defaults, most of them derived from your other colors.
A ``Typography`` conformer likewise gets the weight variants from its base slots.

## Read tokens in your own views

Resolve values from the theme instead of writing literals, so your views follow the same theme
as the packaged ones.

```swift
struct Tag: View {
    let title: String
    @Environment(\.designTheme) private var theme
    @Environment(\.controlSize) private var controlSize

    var body: some View {
        let metrics = theme.controls.metrics(for: controlSize)
        Text(title)
            .font(theme.typography.control)
            .padding(.horizontal, metrics.horizontalInset)
            .padding(.vertical, metrics.verticalInset)
            .frame(minHeight: metrics.height)
            .background(theme.colors.interactiveSubtle, in: .capsule)
    }
}
```

## Control sizes

``Controls/metrics(for:)`` turns a SwiftUI `ControlSize` into a ``ControlMetrics`` value.
``DefaultControls`` uses these dimensions, in points:

| Control size | Height | Horizontal inset | Vertical inset |
| --- | --- | --- | --- |
| `.mini` | 24 | 8 | 2 |
| `.small` | 32 | 12 | 4 |
| `.regular` | 44 | 16 | 8 |
| `.large` | 52 | 20 | 12 |
| `.extraLarge` | 60 | 24 | 16 |

The height is a minimum. Content that needs more room, such as text at an accessibility size,
makes the control taller.

Set the size on a control or on any container, exactly as for system controls:

```swift
VStack {
    ThemeButton("Save") { save() }
    PillChip("Favorites", isSelected: isFavorite) { isFavorite.toggle() }
}
.controlSize(.small)
```

These follow the control size, and all of them are in the `Components` product:

- `ThemeButton`, and native buttons styled with `.buttonStyle(.theme)`
- `PillChip`, `ActionPill`, and anything using `designPillMetrics(horizontalPadding:)`,
  such as the assistant quick-action chips
- `SegmentedPicker`, whichever `ThemeSegmentedPickerStyle` draws it

Other components keep one size. Rows, fields, the menu picker and icon-only buttons are sized by
``Controls/minimumHitTarget``, the typography tokens and the spacing tokens.

## Hit targets are separate from height

A compact control can draw shorter than a fingertip. ``Controls/minimumHitTarget`` (44 points by
default) is the smallest side of the area that responds to touch, and themed buttons, pills and
segments keep it at every size. On macOS, mouse clicks stay limited to what the control draws.

## State opacity

``Controls/opacity(isEnabled:isPressed:)`` resolves how a custom control looks while pressed or
disabled: ``Controls/disabledOpacity`` wins over ``Controls/pressedOpacity``.

```swift
struct FadingButtonStyle: ButtonStyle {
    @Environment(\.designTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(theme.controls.opacity(isEnabled: isEnabled, isPressed: configuration.isPressed))
    }
}
```
