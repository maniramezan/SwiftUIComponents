# Modifiers

The theme-aware `View` modifiers `Components` adds, and when to reach for each.

## Overview

Styling concerns that more than one component shares — card and capsule
surfaces, chip metrics, text roles, notice cards, the Liquid Glass fallback, the
skeleton shimmer — are exposed as `design*` modifiers on `View`. They read the
active `Theme` from the environment and resolve spacing, radius, colour, and
typography from its tokens, so a re-themed app restyles without touching call
sites.

Prefer these over a hand-rolled equivalent. A local `RoundedRectangle`
background with a literal corner radius drifts from the theme the moment a token
changes; `designCardSurface()` does not. The same applies to chip padding,
control sizes, and text styling.

> Note: These are extensions on `SwiftUI.View`. DocC is built with
> `--exclude-extended-types`, so they have no generated symbol pages — this
> article is their reference. The consumer-facing copy lives in
> [`docs/ai-integration.md`](https://github.com/maniramezan/SwiftUIComponents/blob/main/docs/ai-integration.md).

## Surfaces

- term `designCardSurface(showStroke: Bool = true)`:
  Rounded card fill with an optional hairline border. Padding and radius come
  from the theme. Pass `showStroke: false` for a borderless card.
- term `designCapsuleSurface(isSelected: Bool = false)`:
  Pill-shaped fill for chips and tags. `isSelected` swaps to the selected
  treatment. Combine with `designPillMetrics()` for sizing.
- term `designInputSurface()`:
  Text-field background — the fill and corner radius used by ``SearchBar`` and
  themed `TextField`s.
- term `designSelectableCardSurface(isSelected: Bool, cornerRadius: CGFloat? = nil)`:
  Adaptive card surface that carries a selected state: a `primary` outline, an
  `interactiveSubtle` tint on glass, and the selected accessibility trait. Follows Reduce
  Transparency like `designAdaptiveSurface`. Pass `cornerRadius` to override the theme
  radius for one call.
- term `designNoticeCard(background: Color, cornerRadius: CGFloat? = nil, padding: CGFloat? = nil)`:
  Full-width, padded, rounded container for inline notice, banner, and error
  cards. Defaults: `spacing.twoUnits` padding, `radius.oneAndHalfUnits` corner.

```swift
Text("Saved")
    .designCardSurface()

Text("Offline")
    .designNoticeCard(background: theme.colors.error)
```

## Chips

- term `designPillMetrics(horizontalPadding: CGFloat? = nil)`:
  Capsule-pill insets and height from `theme.controls` for the environment's
  `controlSize`, and a capsule touch area no smaller than
  `controls.minimumHitTarget`. Pair with `designCapsuleSurface(...)` rather than
  hand-rolling chip backgrounds.

## Segmented picker

The first three configure every ``SegmentedPicker`` in the hierarchy below them, and the nearest
modifier wins. The last two apply to a single segment inside a picker's content.

- term `segmentedPickerStyle(_ style: some ThemeSegmentedPickerStyle)`:
  Chooses the appearance: `.automatic` (the default, a soft tinted indicator), `.prominent` (the
  selected segment filled with the primary color), or a custom ``ThemeSegmentedPickerStyle``.
- term `segmentedPickerSizing(_ sizing: SegmentedPickerSizing)`:
  Chooses how segments share width. `.intrinsic` (the default) makes the picker as wide as its
  labels; `.equal` and `.proportional` fill the available width.
- term `segmentedPickerOverflow(_ overflow: SegmentedPickerOverflow)`:
  Chooses what happens when the segments do not fit. `.scroll` (the default) scrolls them with
  fading edges and keeps the selection in view; `.truncate` shrinks them and truncates labels.
- term `segmentBadge(_ badge: SegmentBadge?)`:
  Shows a ``SegmentBadge`` after a segment's label: `.dot`, `.count(_:)` or `.text(_:)`. A count
  above 99 is drawn as "99+" and still spoken in full; a count of zero shows nothing.
- term `segmentDisabled(_ isDisabled: Bool = true)`:
  Prevents one segment from being selected. Use SwiftUI's `disabled(_:)` on the picker to disable
  all of it.

```swift
SegmentedPicker(selection: $folder) {
    Text("Inbox").tag(Folder.inbox).segmentBadge(.count(unreadCount))
    Text("Archive").tag(Folder.archive).segmentDisabled(isOffline)
}
.segmentedPickerStyle(.prominent)
.segmentedPickerSizing(.equal)
.controlSize(.small)
```

## Numeric input

- term `numericInput(text: Binding<String>, allowsDecimal: Bool = false, allowsNegative: Bool = false)`:
  Filters the initial text and subsequent typed, pasted, or programmatic changes to decimal
  digits. Apply it using the field's own binding. Enable decimals to keep one separator from
  the environment locale, or negatives to keep one leading minus sign. Grouping separators
  and other characters are removed. Empty text and incomplete numbers remain editable;
  callers own parsing, range validation, and rounding. Option and locale changes reapply
  filtering. On iOS and Mac Catalyst the modifier also selects a suitable numeric keyboard.

```swift
TextInputField("Count", text: $count)
    .numericInput(text: $count)

TextInputField("Value", text: $value)
    .numericInput(text: $value, allowsDecimal: true, allowsNegative: true)
```

## Typography

- term `designTextStyle(_ role: TextRole)`:
  Font and foreground colour for a semantic ``TextRole`` — `.title`,
  `.headline`, `.body`, `.secondary`, `.caption`, `.error`.

```swift
Text("Section")
    .designTextStyle(.headline)
```

- term `typography(_ slot: TypographySlot)`:
  The font of one rung of the type scale, and nothing else, for text that picks its own
  color. The call site never names a raw `Font`.

```swift
Text("Section")
    .typography(.headlineSemibold)
```

## Feedback

- term `designGhostShimmer()`:
  Sweeps a soft highlight band across skeleton content so ``GhostLoadingBlock``
  placeholders read as in-progress rather than frozen. Apply once at the root of
  a skeleton layout, not per block. Static under Reduce Motion; the
  `\.isGhostShimmerDisabled` environment value forces the static form for
  deterministic snapshots.
- term `toast(_:role:systemImage:isPresented:edge:duration:action:)` and
  `toast(isPresented:edge:duration:content:)`:
  Presents a transient ``ToastView`` over a full-bleed parent. Top/bottom
  placement is safe-area-aware, honours Reduce Motion, and swipe-to-dismiss is
  always on. Replacing a visible message toast restarts its deadline and announces the new
  message or role; changing duration also restarts it, and adding an action cancels a pending
  timer. Custom content is not tracked, so replacing it keeps the current deadline.

```swift
VStack {
    GhostLoadingBlock(width: 160, height: 16)
    GhostLoadingBlock(height: 88)
}
.designGhostShimmer()
```

## Adaptive (Liquid Glass)

Both honour the `UIDesignRequiresCompatibility` Info.plist key — when it is
`true`, the fallback is always used regardless of OS version.

- term `designAdaptiveSurface(tint:interactive:cornerRadius:shape:fallbackBorderColor:fallbackBorderWidth:)`:
  Glass surface on iOS/macOS 26+, `.ultraThinMaterial` below. Every argument has a default:
  `tint` colours the glass, `interactive` lets it respond to pointer and press, `shape` is an
  ``AdaptiveSurfaceShape`` (`.roundedRectangle` by default, using `cornerRadius`), and the two
  `fallbackBorder` arguments outline the material fallback. Reduce Transparency uses a regular
  material.
- term `designAdaptiveButtonStyle(prominent: Bool = false)`:
  `.glass` / `.glassProminent` button style on 26+, `.bordered` /
  `.borderedProminent` below.

## Pagination

Both target ``TitledPageView`` in the hierarchy below them.

- term `designPaginationStyle(_ style: PaginationStyle)`:
  Overrides per-call pagination styling. Each non-`nil` property of `style` wins
  over the theme; `nil` properties keep resolving from the `Theme`.
- term `designSwipeHint(_ config: TitledPageSwipeHintConfig)` / `designSwipeHint(enabled: Bool)`:
  Tunes or disables the automatic swipe-hint animation. The `enabled:` form is
  shorthand for toggling it without touching inherited timing or distance. Apply this narrow
  override closer to the pager than a complete shared configuration. A complete configuration
  replaces all fields; normal SwiftUI environment precedence applies.

## Layout direction

- term `interfaceLayoutDirection(_ direction: LayoutDirection)`:
  Lays out a hierarchy left-to-right or right-to-left and rebuilds it when the direction changes,
  for apps that switch interface language without relaunching. Apply it once at the root of a
  scene's content; a change discards view-local state inside it.

```swift
RootView()
    .interfaceLayoutDirection(isRightToLeft ? .rightToLeft : .leftToRight)
```

## Orbits

These modifiers configure ``OrbitingSphere`` instances in the hierarchy below them. The closest
configuration or motion modifier wins; local style and pause overrides preserve other inherited fields.
Use SwiftUI's `frame` modifiers to size a canvas. With no finite size proposal, its ideal square side
is `theme.spacing.sixUnits * 6`; automatic radius follows the shorter side of the actual canvas.

- term `sphereOrbitConfiguration(_ configuration: SphereOrbitConfiguration)`:
  Shares projection, radius, starting phase, and guide visibility. A `nil` radius uses 38% of the
  shorter canvas side for a ring or 30% for the spatial projection.
- term `sphereOrbitMotion(_ motion: SphereOrbitMotion)`:
  Shares revolution timing, pitch, roll, pause state, and collection transition behavior.
  `.continuous` is the default; `.paused` keeps collection transitions while stopping revolution and tilt.
- term `sphereOrbitStyle(_ style: SphereOrbitStyle)`:
  Overrides only the inherited projection, choosing `.ring` or `.spatial`.
- term `sphereOrbitPaused(_ paused: Bool = true)`:
  Overrides only the inherited pause state. Resuming preserves elapsed time. Accessibility and scene
  state can also pause continuous motion; Reduce Motion uses fades for collection transitions.

## Topics

### Supporting types

- ``TextRole``
- ``SegmentedPickerSizing``
- ``SegmentedPickerOverflow``
- ``SegmentBadge``
- ``ThemeSegmentedPickerStyle``
- ``TypographySlot``
- ``AdaptiveSurfaceShape``
- ``PaginationStyle``
- ``TitledPageSwipeHintConfig``
- ``SphereOrbitConfiguration``
- ``SphereOrbitMotion``
