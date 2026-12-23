# ``Components``

Themeable, cross-platform SwiftUI views and modifiers built on top of `DesignSystem` tokens.

## Overview

`Components` provides production-ready UI building blocks — buttons, inputs, list rows, avatars, progress, cards, layout containers, paging, carousels, feedback states, and chat UI — that automatically adapt to whatever `Theme` is injected through the environment.

### Theming and control size

Apply `designTheme(_:)` from `DesignSystem` near the root to restyle every component. Themed
buttons, pills and ``SegmentedPicker`` also follow `controlSize(_:)`. The *Theming and control
sizing* article in the `DesignSystem` documentation lists the tokens and default dimensions.

### Indexed carousel content

Use the `indexedContent` initializer of ``CarouselRow`` or ``CarouselShelf`` when a view needs both the item and its zero-based offset in the collection. It takes an explicit `id` key path. The offset follows the collection order across rows. Keep item identity independent of that offset when items can move.

### Interactive Showcase

Clone the repository and open the package in Xcode to interact with every component live. `ComponentShowcase` is a library target: preview `ShowcaseRootView` (or any `*DetailView`) in the canvas, or host `ShowcaseRootView()` from a scratch app target.

```bash
open Package.swift   # Opens in Xcode
```

Use `showsItemTitles: false` on ``ExpandableFloatingActionButton`` for an icon-only
expanded menu. Supply each action as a SwiftUI `Label` to retain its accessible title.
Pass `edge: .leading` to pin an upward or downward menu to the leading edge.

### Questionnaires

``QuestionnaireView`` presents one question per page. Single-choice and boolean inputs
use bullet rows; multiple-choice inputs use checkmark rows. Set
``QuestionnaireQuestion/choiceStyle`` to choose bullets, checkmarks, or wrapping chips.
The question kind determines selection cardinality independently of its presentation.
Free-form text, bounded numbers, and compact date fields are built in. Boolean questions
start unanswered, and both `true` and `false` satisfy a required question.

For a caller-owned calendar or another specialized control, use
``QuestionnaireQuestionKind/custom`` and the view's `customInput` initializer.
Write a supported ``QuestionnaireAnswer`` through the builder's binding only when valid;
write `nil` while incomplete. The caller owns custom validation and accessibility.
Custom inputs have no implicit answer. Questions without a custom builder are dropped
with a logged fault. Every required question is checked again before submission.

The showcase provides directly selectable examples for every kind, a labeled rating
scale composed from single choice, and a **Custom component example** using a calendar.

See <doc:QuestionnaireGuide> for composition guidance and additional survey formats.

## Topics

### Essentials

- <doc:Modifiers>

### Buttons

- ``ThemeButton``
- ``ThemeButtonVariant``
- ``ThemeButtonStyle``
- ``CompactActionButton``
- ``FloatingActionButton``
- ``ExpandableFloatingActionButton``
- ``FloatingActionButtonDirection``

### Controls

Filter a numeric field with `numericInput(text:allowsDecimal:allowsNegative:)`; see <doc:Modifiers>.

- ``SearchBar``
- ``TextInputField``
- ``ThemeToggleStyle``
- ``QuestionnaireView``
- ``QuestionnaireQuestion``
- ``QuestionnaireQuestionKind``
- ``QuestionnaireChoiceStyle``
- ``QuestionnaireOption``
- ``QuestionnaireAnswer``
- <doc:QuestionnaireGuide>

### Selection

``SegmentedPicker`` takes its segments as views tagged with the value they select, like SwiftUI's
`Picker`, and reads its style, sizing and overflow behavior from the environment; see
<doc:Modifiers>. Its height follows `controlSize(_:)`. Conform to ``ThemeSegmentedPickerStyle`` to
draw the control, the selection indicator and the segment labels yourself while the picker keeps
layout, scrolling, selection and accessibility.

- ``SegmentedPicker``
- ``SegmentedPickerSizing``
- ``SegmentedPickerOverflow``
- ``SegmentBadge``
- ``ThemeSegmentedPickerStyle``
- ``AutomaticSegmentedPickerStyle``
- ``ProminentSegmentedPickerStyle``
- ``SegmentedPickerStyleConfiguration``
- ``SegmentedPickerSegmentConfiguration``

``SelectionListView`` renders a ``SelectionNode`` tree of any depth: parents expand inline,
search filters every level, and a parent summarizes the selected rows below it.

- ``MenuPicker``
- ``MenuPicker/PresentationStyle``
- ``MenuPicker/PresentationStyle/wheel``
- ``SelectionListView``
- ``SelectionListContentView``
- ``SelectionNode``
- ``PillChip``
- ``ActionPill``

### Indicators

- ``Badge``
- ``AvatarView``
- ``ThemeProgressViewStyle``

### Typography

- ``TextRole``
- ``TypographySlot``

### Surfaces

Card, capsule, input, selectable, notice, and adaptive glass surfaces are `View` modifiers; see
<doc:Modifiers>.

``OrbitingSphere`` takes only identifiable models and center/satellite content builders.
Use `sphereOrbitStyle(_:)` for projection, `sphereOrbitPaused(_:)` to pause continuous motion,
and SwiftUI's `frame` modifiers for canvas size. Reuse ``SphereOrbitConfiguration`` through
`sphereOrbitConfiguration(_:)` for placement and guide settings, and ``SphereOrbitMotion``
through `sphereOrbitMotion(_:)` for revolution, tilt, and collection transitions.
Modifiers apply to descendant orbits; the closest settings win. Style and pause overrides
preserve other inherited configuration. See <doc:Modifiers> for modifier details.

Use ``SphereOrbitTilt`` to configure ``SphereOrbitMotion`` pitch and roll independently.
Each tilt provides a center angle, a maximum deviation, and an optional cycle duration
in seconds. Omitting the duration preserves timing relative to satellite revolutions;
zero deviation holds a fixed orientation. Tilt configuration applies only to the spatial style.

``OrbitingSphere`` animates inserted and removed satellites with scaling and fading, while existing
items follow the orbit to their new spacing. Stable item identities preserve content and rotation.
These transitions work while continuous motion is paused; set the motion's `animatesChanges` to `false` to disable
them. Reduce Motion uses fades and immediate spacing updates.
Disappearing pauses elapsed time; reappearing resumes accumulated motion while the view's state is retained.

- ``SphereView``
- ``OrbitingSphere``
- ``SphereOrbitStyle``
- ``SphereOrbitTilt``
- ``SphereOrbitConfiguration``
- ``SphereOrbitMotion``
- ``AdaptiveSurfaceShape``
- ``FlipCard``
- ``DisclosureCard``
- ``FlipAxis``

### Layout

- ``ThemeDivider``
- ``Container``
- ``ContainerStyle``
- ``FlowLayout``
- ``SectionHeader``
- ``ListRow``

### Navigation

Both are toolbar content. Disable the confirm button with ``ConfirmToolbarButton/disabled(_:)``,
and attach automation identifiers and VoiceOver hints with the `accessibilityIdentifier(_:)` and
`accessibilityHint(_:)` methods of either button.

- ``DismissToolbarButton``
- ``ConfirmToolbarButton``

### Pagination

Title peeking controls appearance only; every mode retains the full page collection and permits
navigation in either direction. `.none` shows only the selected title. With Reduce Motion enabled,
`PaginationStyle.reduceMotionUsesCrossfade` selects opacity transitions for pages and titles.
Stable model IDs connect page content and selection across updates. Titles are read from live models
so Observation can track title changes even when the pager is constructed once. Crossfades create
page content on first selection and keep visited pages mounted while their IDs remain in the collection,
preserving page-local state. Inactive pages are hidden from interaction and accessibility.

``TitledPageView/titleAlignment(_:)`` and ``TitledPageView/indicatorStyle(_:)`` adjust the default title
strip and indicator; ``TitledPageView/titleContent(_:)`` and ``TitledPageView/footerContent(_:)`` replace
them. A swipe updates only the title and footer, never the page content.

- ``TitledPageView``
- ``TitledPageTitleAlignment``
- ``TitledPageViewContext``
- ``PaginationIndicatorStyle``
- ``PaginationPeekDirection``
- ``PaginationStyle``
- ``TitledPageSwipeHintConfig``

### Collections

- ``CarouselRow``
- ``CarouselItemSizing``
- ``CarouselSnapping``
- ``CarouselBoard``
- ``CarouselBoardContent``
- ``CarouselShelf``
- ``CarouselShelfConvertible``
- ``CarouselShelfBuilder``

### Feedback

``StructuredChatBubbleView`` retains an observable presentation model that prepares sections and
attributed fallback text only when its message or parsing policy changes. Lifecycle-bound preparation
keeps view initialization cheap; pending preparation displays the current source text.

- ``EmptyStateView``
- ``LoadingView``
- ``GhostLoadingBlock``
- ``AsyncContentView``
- ``LoadMoreFooter``
- ``ErrorBanner``
- ``ErrorSection``
- ``ToastView``
- ``ToastRole``
- ``ToastAction``
- ``ChatBubble``
- ``ChatBubbleView``
- ``ChatMessageRole``
- ``ChatMessageRole/horizontalAlignment(in:)``
- ``ChatComposer``
- ``ChatComposerVoiceInput``
- ``ChatComposerVoiceState``
- ``TypingDotsView``
- ``TypingIndicatorBubbleView``
- ``StructuredChatBubbleView``
- ``AssistantConversationState``
- ``AssistantConversationList``
- ``AssistantQuickActionChipRow``
- ``AssistantQuickActionState``
- ``AssistantContextCard``
- ``AssistantDisclaimerFooter``
- ``AssistantStatusBanner``
- ``AssistantUnavailableBanner``
- ``AssistantUpgradeNotice``
- ``AssistantLimitPromptCard``
- ``TypewriterReveal``

### Media

``CachedAsyncImage`` identifies requests by URL and the reference identity of the
`DesignSystem.ImageCacheStore` injected with `.imageCache(_:)`. The store owns caching policy; the
view decodes off the main actor and retains only its current decoded result. A URL without a store
logs a fault and keeps the placeholder. Changing the URL or store cancels the previous request and replaces stale content
with the placeholder. Cache stores must be actors or concurrency-safe reference types.


- ``CachedAsyncImage``

### Parsing

``StructuredMessageParser`` retains heading identity across repeated parses, including duplicate
headings. It returns `nil` instead of discarding a preamble or accepting an unclosed fence. Code
fences and indented code do not produce sections; bare-label promotion applies only at line starts.
`Section(id:title:body:)` accepts explicit `String` identity for manually constructed sections.


- ``StructuredMessageParser``
