# AI-Assisted Integration

When you use Claude Code (or another AI assistant that reads `CLAUDE.md` files) in a project that depends on SwiftUIComponents, you can give the AI accurate context about the library by adding a snippet to your project's own `CLAUDE.md`.

**Why this is necessary:** SwiftUIComponents resolves into `.build/checkouts/` when added as an SPM dependency. Claude Code does not auto-load `CLAUDE.md` files inside package checkouts, only files in your own project tree. Pasting the snippet below into your project's `CLAUDE.md` closes that gap.

## How to Use

1. Open or create `CLAUDE.md` in your project's root directory.
2. Copy the entire fenced snippet below and paste it in.
3. Optionally trim sections for products you aren't using.

---

```markdown
## Dependency: SwiftUIComponents

SwiftUIComponents currently ships four SwiftPM library products:

- `DesignSystem`: design tokens and theming primitives.
- `Components`: reusable SwiftUI views and modifiers. Depends on `DesignSystem`.
- `ComponentShowcase`: demo/reference screens exposed as a library product for previews and exploration. Do not depend on this from production app targets.
- `SwiftUIComponentsDynamic`: one dynamic library containing `DesignSystem` and `Components`.

For application code, import the first two:

    // tokens: spacing, radius, stroke, controls, motion, colors, typography
    import DesignSystem
    // views and modifiers — depends on DesignSystem
    import Components

Platforms: iOS 18+, macOS 15+, Mac Catalyst 18+. Swift language mode: 6 (strict concurrency).

### Package Architecture Decisions

- `DesignSystem` owns reusable token contracts, neutral defaults, and theme environment wiring. App-specific theme implementations belong in the consuming app.
- `Components` owns reusable UI primitives and view modifiers. Shared app UI should live here, not in `ComponentShowcase`.
- `ComponentShowcase` is for demos, previews, and exploration only. Do not import it into shipping app code.
- Apply `.designTheme(...)` once near the root of a feature or app. Components read the active theme from the environment.
- Prefer composing with existing components and modifiers before creating app-local lookalikes.

### Spheres and Orbits

`SphereView(diameter:tint:content:)` draws a shaded sphere with arbitrary upright content.
Its default diameter is `theme.spacing.sixUnits * 2`, and tint defaults to `theme.colors.primary`.

`OrbitingSphere(_:center:satellite:)` accepts an array of uniquely identifiable models and real
SwiftUI center/satellite views. Use your existing models; no package-specific data model is required.
Configure appearance and behavior with modifiers (`SphereOrbitStyle` is the projection):

    OrbitingSphere(items) {
        SphereView { Image(systemName: "plus") }
    } satellite: { item in
        Button(item.label) { select(item) }
    }
    .sphereOrbitStyle(.ring)
    .sphereOrbitPaused()
    .frame(width: 300, height: 300)

- `.sphereOrbitStyle(_:)` selects `.spatial` for perspective and occlusion, or `.ring` for a flat circle.
- `.sphereOrbitPaused(_ paused: Bool = true)` pauses revolution and tilt while preserving elapsed time.
  Use it for interactive controls. Collection transitions remain enabled.
- `.sphereOrbitConfiguration(_:)` accepts a reusable
  `SphereOrbitConfiguration(style:radius:phase:showsOrbit:)` value for placement and the decorative guide.
- `.sphereOrbitMotion(_:)` accepts a reusable
  `SphereOrbitMotion(isPaused:revolutionDuration:pitch:roll:animatesChanges:)` value.
  Presets `.continuous` and `.paused` retain animated collection changes.

All four modifiers apply to descendant orbits, including through custom container views.
The closest configuration or motion modifier wins. The style and pause modifiers change only
their corresponding field, preserving inherited radius, tilt, timing, and transition settings.
Place those local overrides closer to the orbit than a shared configuration modifier.

The canvas accepts its parent's size proposal. Use ordinary `.frame` modifiers to size it;
without finite constraints, its ideal square side is `theme.spacing.sixUnits * 6`.
When only one proposed dimension is finite, the canvas uses a square. Rectangular frames center the orbit and use
the shorter side to calculate automatic radius: 30% for `.spatial`, 38% for `.ring`.
Sizing the center and satellites to fit is the caller's responsibility; content is not clipped.

Revolution timing defaults to `theme.motion.orbitalRevolutionDuration` (12 seconds per turn).
Reduce Motion, VoiceOver, and inactive scenes pause continuous motion automatically.
Disappearing pauses elapsed time; reappearing resumes accumulated motion while the view's state is retained.
Insertions and removals scale and fade satellites; survivors follow the orbit to their new spacing.
Keep each model's ID stable when updating the array. Transitions work while paused, and use
`theme.motion.animation(reducingMotion:)`. Reduce Motion fades only and updates spacing immediately.
Set `animatesChanges: false` in the motion settings to apply collection updates immediately.

The motion settings' `pitch` and `roll` each accept a `SphereOrbitTilt(center:amplitude:cycleDuration:)`.
Angles use SwiftUI `Angle`; amplitude is the maximum deviation on either side of the center.
Zero amplitude holds a fixed angle. Defaults are `.defaultPitch` (−0.65 ± 0.30 radians) and
`.defaultRoll` (0 ± 0.50 radians). A `nil` cycle duration follows satellite timing: pitch completes
one oscillation in `revolutionDuration / 0.37` seconds, roll in `revolutionDuration / 0.23` seconds.
Set a positive duration in seconds to control each tilt independently of satellite speed.
Both start at their center toward the positive limit, share pause/accessibility behavior, and are
ignored by `.ring`. Nonfinite centers and nonfinite/negative amplitudes log faults and use zero;
nonpositive or nonfinite cycle durations log faults and use `nil`.

    OrbitingSphere(items) {
        SphereView { Text("Center") }
    } satellite: { item in
        SphereView { Text(item.label) }
    }
    .sphereOrbitConfiguration(.init(radius: 90, showsOrbit: false))
    .sphereOrbitMotion(
        .init(
            revolutionDuration: 18,
            pitch: .init(center: .degrees(-35), amplitude: .degrees(20), cycleDuration: 24),
            roll: .init(center: .zero, amplitude: .degrees(30), cycleDuration: 40)
        )
    )
    .frame(width: 320, height: 320)

Do not make essential content accessible only through continuously moving or occluded satellites.
Provide stationary controls or use `.sphereOrbitStyle(.ring)` with `.sphereOrbitPaused()`.

### Theme Setup (required)

Apply once at the root of your view hierarchy; all child components inherit it via SwiftUI environment:

    ContentView()
        .designTheme(DefaultTheme())

To create a custom theme, conform a struct to `Theme` and provide seven properties:
`spacing` (`Spacing`), `radius` (`Radius`), `stroke` (`Stroke`), `controls` (`Controls`),
`motion` (`Motion`), `colors` (`ColorTheme`), and `typography` (`Typography`). Or pass only the
groups that differ to `DefaultTheme`; the defaults are `DefaultSpacing`, `DefaultRadius`,
`DefaultStroke`, `DefaultControls`, `DefaultMotion`, `DefaultColors`, and `DefaultTypography`:

    DefaultTheme(
        spacing: DefaultSpacing(twoUnits: 18),
        radius: DefaultRadius(oneAndHalfUnits: 10),
        typography: DefaultTypography(fontFamily: "Avenir Next")
    )

The stroke scale is independent of layout spacing. Shared separators use
`stroke.hairline` and linear progress tracks use `stroke.thick`. Set a custom
scale with `DefaultTheme(stroke: DefaultStroke(thick: 6))`.

Place `ThemeDivider()` between sections in a vertical stack. It fills the
available horizontal space with the current theme's separator color and
hairline width.

### Driving AsyncContentView From Your Own State

`AsyncContentView` accepts any `AsyncLoadable`, not only `LoadingState`. If your app
already owns a state enum with its own error type, conform it once instead of converting at
every call site:

    extension MyState: AsyncLoadable {
        var loadingState: LoadingState<Value, MyError> {
            switch self {
            case .idle: .idle
            case .loading: .loading
            case .loaded(let value): .loaded(value)
            case .failed(let error): .failed(error)
            }
        }
    }

    AsyncContentView(state: viewModel.state) { value in ... }
        loadingContent: { LoadingView() }
        errorContent: { error in ... }

### Choosing a Product

Link `DesignSystem` and `Components` for an app whose own modules are static, which is the
common case.

Link `SwiftUIComponentsDynamic` instead — one dynamic image vending both targets — when
your own modules are dynamic frameworks. Static products get copied into each of those
frameworks, and the duplicate `Bundle.module` lookup that follows kills hostless test
bundles (the xctest agent is `Bundle.main`, so the resource bundle is not found). Imports
are unchanged either way:

    .package(url: "https://github.com/maniramezan/swiftuicomponents", from: "0.31.1")
    // then link the product "SwiftUIComponentsDynamic"

    import DesignSystem
    import Components

### Reading Tokens in Custom Views

    @Environment(\.designTheme) var theme
    // CGFloat
    theme.spacing.twoUnits
    // Color  (@MainActor)
    theme.colors.primary
    // Color (@MainActor)
    theme.colors.controlTrack
    // Font   (@MainActor)
    theme.typography.body
    // Font (@MainActor)
    theme.typography.captionBold

`ColorTheme` also exposes role tokens beyond the core palette: `controlTrack` (the recessed
fill behind a control's moving part), `interactiveSubtle` (a faint wash of `primary` for chip
fills and selected rows), `onOverlay` (a light foreground for content on imagery), `shadow`,
and `shimmerHighlight`. Each has a protocol-extension default, most of them derived from the
conformer's own colors, so a custom `ColorTheme` overrides only what it needs.

Skeleton shimmer (apply once at the root of a skeleton layout, not per block; static under
Reduce Motion, and `\.isGhostShimmerDisabled` forces the static form for snapshot tests):

    VStack { GhostLoadingBlock(height: 16); GhostLoadingBlock(height: 88) }
        .designGhostShimmer()

`Typography` also exposes a weight ladder over its base slots — `largeTitleBold`,
`title2Bold`, `title2Semibold`, `title3Bold`, `title3Semibold`, `headlineSemibold`,
`bodySemibold`, `bodyMedium`, `subheadlineMedium`, `subheadlineSemibold`, `footnoteSemibold`,
`captionSemibold`, `captionBold`, `caption2Bold`. Each has a protocol-extension default
derived from the conformer's own slot, so a custom `Typography` inherits the whole ladder
(custom font family included) and overrides only what its scale defines differently. Reach
for these instead of re-weighting a slot inline at the call site.

`TypographySlot` names any one of those members (base slot or weight variant) as a
type-safe value, and `Text("…").typography(.headlineSemibold)` sets a view in that slot's
font — the call-site-safe alternative to passing a raw `Font`. `typography(_:)` applies
font only; compose `.foregroundStyle(…)` yourself. `TypographySlot.font(_:)` resolves the
`Font` directly when a view needs the value. `designTextStyle(_:)` instead takes a semantic
`TextRole` and sets both font and color.

`DefaultTypography(fontFamily:)` applies its family to every slot, including `control`, which the pickers use.

All `colors` and `typography` access is @MainActor — use only from View.body or @MainActor functions.

### Component Reference

Buttons:
    ThemeButton("Label", variant: .primary, isLoading: false) { }
    // ThemeButtonVariant: .primary (default) | .secondary | .tertiary | .destructive
    ThemeButton(variant: .secondary, action: { }) { Label("Share", systemImage: "square.and.arrow.up") }
    Button("Label") { }.buttonStyle(.theme)
    Button("Label") { }.buttonStyle(.theme(.secondary))
    // height and insets come from theme.controls for the environment's control size
    ThemeButton("Label") { }.controlSize(.small)
    // .buttonStyle(.theme) is ThemeButtonStyle(); .theme(variant) is ThemeButtonStyle(variant:)

Floating action buttons:
    FloatingActionButton(showsTitle: false, action: { addItem() }) {
        Label("Add item", systemImage: "plus")
    }
    ExpandableFloatingActionButton(
        items: actions,
        isExpanded: $isExpanded,
        direction: .up,
        edge: .trailing,
        showsTitle: false,
        showsItemTitles: true,
        collapsesOnSelection: true,
        isItemDisabled: { $0.isDisabled },
        isItemSelected: { $0.isOn },
        onSelect: { performAction($0) }
    ) { expanded in
        Label("Actions", systemImage: expanded ? "xmark" : "plus")
    } itemLabel: { item in
        Label(item.title, systemImage: item.symbol)
    }
    .triggerAccessibilityIdentifier("actions.trigger")
    .itemAccessibilityIdentifier { "actions.item.\($0.id)" }
    .frame(width: 280, height: 320)
    Items are caller-owned Identifiable values with unique stable IDs. FloatingActionButtonDirection: .up (default),
    .down, .leading, .trailing; horizontal directions mirror in right-to-left layouts.
    edge (.trailing default, or .leading) pins the trigger and actions for .up and .down,
    mirroring with layout direction; horizontal directions ignore it.
    Supply a finite presentation frame, normally in an overlay. Only the action strip scrolls.
    The trigger remains fixed and the first item is nearest it. Both trigger labels are measured
    together to keep its size stable. All labels are caller-localized SwiftUI content.
    Set showsItemTitles to false for icon-only menu actions; SwiftUI Label titles remain accessible.
    isItemSelected marks toggle-style actions: selected surface plus the selected trait.
    triggerAccessibilityIdentifier(_:) and itemAccessibilityIdentifier(_:) return copies whose
    internally rendered buttons carry UI automation identifiers; nil keeps the system default.
    .disabled() disables the whole component. Empty items log a fault, disable the trigger,
    and reset expansion. Selection collapses before onSelect unless collapsesOnSelection is false.
    Escape and accessibility escape dismiss the strip; outside-tap dismissal is caller-managed.
    Collapsing by the trigger, a selection, or Escape returns focus to the trigger, before onSelect
    runs. A collapse you drive through isExpanded leaves focus where it is.

Toolbar buttons (toolbar content for sheets and modals):
    content.toolbar {
        // xmark in the cancellation position
        DismissToolbarButton { close() }
        // systemImage defaults to "checkmark"; the label is read by VoiceOver
        ConfirmToolbarButton(accessibilityLabel: "Save") { save() }
            // a method of the button: toolbar content has no SwiftUI .disabled(_:)
            .disabled(!hasChanges)
    }

Compact action:
    // CompactActionButton and MenuPicker take their drawn size from .controlSize(_:).
    CompactActionButton(title: "Action", icon: "star") { performAction() }
        .disabled(isBusy)

Section header:
    SectionHeader(title: "Items", actionLabel: "Action", onAction: { performAction() }, titleFont: nil)

Cached images:
    // inject the store once near the root with .imageCache(_:), or around a single view
    CachedAsyncImage(url: imageURL) { image in
        image.resizable().scaledToFit()
    } placeholder: {
        ProgressView()
    }
    .imageCache(imageStore)

`ImageCacheStore` is `AnyObject & Sendable`: use an actor or concurrency-safe reference type.
Keep the store's identity stable while its contents remain authoritative. The URL and store identity
jointly identify the request; replacing either cancels loading and clears stale displayed content.
The store owns caching policy. Images are decoded off the main actor and retained only by the view for
its current request. No decoded results are shared globally. Missing URLs or stores display the
placeholder (a URL without a store also logs a fault); invalid image bytes are evicted through
`removeValue(for:)`.

Search:
    SearchBar(text: $query, placeholder: "Search", onSubmit: { })
        .fieldAccessibilityIdentifier("search.field")
        // Focus it like a TextField: @FocusState private var isSearching: Bool
        .focused($isSearching)
    // Use fieldAccessibilityIdentifier, not .accessibilityIdentifier on the bar: SwiftUI copies a
    // container's identifier onto the search icon too, so a lookup would match two elements.

Labeled text field (title above, helper or error text below; error wins and is read to VoiceOver):
    TextInputField("Email", text: $email, prompt: "name@example.com",
                   // errorMessage: String?
                   helperText: "Used for sign-in only.", errorMessage: emailError)
    TextInputField("Password", text: $password, isSecure: true)
    // Apply .textContentType / .keyboardType / .submitLabel to the TextInputField; they flow through.

Toggle:
    Toggle("Label", isOn: $isOn).toggleStyle(ThemeToggleStyle())
    // mixed values draw the thumb in the middle; activating turns every source on
    Toggle("All", sources: $items, isOn: \.isOn).toggleStyle(ThemeToggleStyle())

Numeric input (reuse the field's binding; digits only by default):
    TextInputField("Count", text: $count)
        .numericInput(text: $count)
    TextField("Value", text: $value)
        .numericInput(text: $value, allowsDecimal: true, allowsNegative: true)
    Filters initial text and typed, pasted, or programmatic changes to decimal digits.
    Optional decimals keep one environment-locale separator; optional negatives keep one leading minus.
    Grouping separators and other characters are removed. Empty and incomplete numbers stay editable.
    Locale and option changes reapply filtering. Callers own parsing, range validation, and rounding.
    iOS and Mac Catalyst select a number pad, decimal pad, or punctuation keyboard as appropriate.

Questionnaire (one question per page; progress bar, Back / Next / Done, optional Skip; owns its scroll view):
    Numeric questions preserve existing negative answers until submission clamps them into range.
    Date questions use a compact date field; the custom calendar showcase uses an expanded month grid.
    The custom calendar records its displayed date immediately; Next or Done is the only confirmation.
    @State var answers: [QuestionnaireQuestion.ID: QuestionnaireAnswer] = [:]
    let options = [QuestionnaireOption(id: "a", title: "Option A"), QuestionnaireOption(id: "b", title: "Option B")]
    QuestionnaireView(
        questions: [
            QuestionnaireQuestion(id: "single", prompt: "Which option do you prefer?", isRequired: true,
                                  kind: .singleChoice(options: options)),
            QuestionnaireQuestion(id: "multiple", prompt: "Which options apply?",
                                  kind: .multipleChoice(options: options), choiceStyle: .checkmarks),
            QuestionnaireQuestion(id: "boolean", prompt: "Include this option?", isRequired: true,
                                  kind: .boolean(trueTitle: "Yes", falseTitle: "No")),
            QuestionnaireQuestion(id: "count", prompt: "How many items?",
                                  kind: .number(unitLabel: nil, range: 0...100, step: 1)),
            QuestionnaireQuestion(id: "date", prompt: "Which date?", kind: .date(range: today...limit)),
            QuestionnaireQuestion(id: "text", prompt: "What would you like to add?",
                                  kind: .text(placeholder: "Write your answer")),
        ],
        answers: $answers,
        // submitTitle: String? (nil = localized "Done")
        onSubmit: { submitted in save(submitted) },
        onSkip: { skip() }
    )
    // The current question is tracked by id, so inserting or reordering questions keeps the person
    // on it; each question starts scrolled to the top. The type is generic over the custom input
    // view (QuestionnaireView<EmptyView> without one).
    // choiceStyle (QuestionnaireChoiceStyle): .automatic (default) | .bullets | .checkmarks | .chips.
    // Automatic uses separate bullet rows for single/boolean and checkmark rows for multiple choice.
    // Styles change presentation; kind determines single versus multiple selection.
    // kind (QuestionnaireQuestionKind): .singleChoice | .multipleChoice | .boolean | .number | .date
    //   | .text | .custom
    // Answers (QuestionnaireAnswer): .choices([optionID]) | .boolean(Bool) | .number(Double)
    //   | .date(Date) | .text(String).
    // Booleans start unanswered; both true and false satisfy a required question.
    // Text supports multiple lines and is trimmed on submission; whitespace alone is unanswered.
    // Required questions block Next and are all checked again before submission.
    // Duplicate question ids, empty option lists and non-finite number/date ranges are dropped with a logged fault.

Custom questionnaire input (caller-supplied calendar, slider, picker, or other control):
    QuestionnaireView(
        questions: [QuestionnaireQuestion(id: "custom", prompt: "Which date?", isRequired: true, kind: .custom)],
        answers: $answers,
        customInput: { question, answer in
            CustomCalendarInput(title: question.prompt, answer: answer)
        },
        onSubmit: { submitted in save(submitted) }
    )
    // CustomCalendarInput is your own View accepting Binding<QuestionnaireAnswer?>.
    // Write .date(selectedDate) when valid or nil while incomplete; custom inputs have no implicit default.
    // The builder runs only for .custom questions. Without it, custom questions are dropped with a logged fault.
    // The caller owns custom validation/accessibility; custom answers reject non-finite numbers/dates,
    // trim text, and deduplicate choices in supplied order (suitable for ranking).
    // Labeled rating/Likert scales compose single choice; the showcase includes a live example.
    // Ranking, matrices, attachments, selection limits, and branching have no built-in implementation.

Badge:
    // standard
    Badge("New")
    // primary color fill
    Badge("Pro", isProminent: true)

Avatar (circular; image, else initials of `name`, else a person symbol; VoiceOver label = name):
    // "AL" monogram, .medium
    AvatarView(name: "Ada Lovelace")
    // sizes: .small | .medium | .large
    AvatarView(name: member.name, image: photo, size: .large)

Linear progress (a ProgressViewStyle; nil fractionCompleted sweeps; under Reduce Motion it pulses
in the middle of the track instead):
    ProgressView("Uploading", value: sent, total: size)
        .progressViewStyle(ThemeProgressViewStyle())
    ProgressView().progressViewStyle(ThemeProgressViewStyle(tint: theme.colors.success))

List row (leading symbol + title/subtitle + any trailing accessory; min hit-target height):
    ListRow("Storage", subtitle: "12 items", systemImage: "internaldrive") { Text("1.2 GB") }
    ListRow("Notifications", systemImage: "bell") { Toggle("Notifications", isOn: $on).labelsHidden() }
    NavigationLink { Detail() } label: { ListRow("About", systemImage: "info.circle") }

Filter chip:
    PillChip("Label", isSelected: isSelected) {
        // action
    }
    ActionPill(action: openItem) { HStack { Text("Type").bold(); Text("Value") } }

Picker (dropdown; no protocol to conform to: `id:` reads each item's unique selection value, `title:`
its display text; the trigger is as wide as the widest title and uses theme.typography.control):
    MenuPicker(items: flavors, id: \.id, selection: $flavorID, title: \.name)
    MenuPicker(items: 9...17, id: \.self, selection: $hour, title: \.description,
        onWidthChange: { newWidth in pickerWidth = newWidth })
    // preferredStyle: .automatic (default) falls back to a wheel sheet past ~30 items; .menu always
    // uses the native dropdown regardless of count. Use .menu to keep a picker visually consistent
    // with a sibling MenuPicker whose item count might otherwise cross that threshold.
    MenuPicker(items: flavors, id: \.id, selection: $flavorID, title: \.name, preferredStyle: .menu)
    // Force a wheel sheet even for short lists on iOS/Mac Catalyst; macOS uses a dropdown.
    MenuPicker(items: flavors, id: \.id, selection: $flavorID, title: \.name, preferredStyle: .wheel)
    // Titles may repeat. A selection that no item has leaves the trigger blank (logged, never traps).

Selection list (for `.sheet`/drawer or inline; single- or multiple-choice; rows are a SelectionNode<ID> tree of any depth — leaf nodes select on tap, parent nodes expand inline to reveal children and summarize the selected ones; node has id, title, optional subtitle/leadingGlyph, children; controlled + content-only — you present it and update selection/dismiss in the callback; isSearchable filters every level, case-insensitive):
    let nodes: [SelectionNode<String>] = [
        .init(id: "water", title: "Water"),
        .init(id: "fruit", title: "Fruit", children: [
            .init(id: "apple", title: "Apple"),
        ]),
    ]
    // Single choice:
    SelectionListView(title: "Category", nodes: nodes, selectedID: choice, isSearchable: true) { id in
        choice = id; isPresented = false
    }
    // Both initializers also take searchPlaceholder: (nil = localized default).
    // Multiple choice (toggle; stays open):
    SelectionListView(title: "Categories", nodes: nodes, selectedIDs: choices) { id in
        choices.formSymmetricDifference([id])
    }
    // Inline embed (no NavigationStack/dismiss — own-screen use), same params minus title, plus
    // showsContainerBackground: (default true):
    SelectionListContentView(nodes: nodes, selectedID: choice, isSearchable: true) { choice = $0 }
        .rowAccessibilityIdentifier { "category.row.\($0)" }
    // rowAccessibilityIdentifier(_:) (also on SelectionListView) gives every row, parents and
    // children included, a UI automation identifier from its node id; nil leaves a row without one.

Segmented picker (horizontal, single-selection; segments are views tagged with the value they
select, as with SwiftUI's `Picker`; any Hashable selection type, no model protocol):
    SegmentedPicker(selection: $filter) {
        Text("All").tag(Filter.all)
        Label("Recent", systemImage: "clock").tag(Filter.recent)
    }
    // ForEach tags each view with the element's identity, so no explicit tag is needed here.
    SegmentedPicker(selection: $filter) { ForEach(Filter.allCases, id: \.self) { Text($0.title) } }
    // Optional selection: nil selects nothing; plain tags match an optional binding.
    SegmentedPicker(selection: $optionalFilter) { Text("All").tag(Filter.all) }
    // Per segment: badge and disabled state. Use .disabled(_:) on the picker to disable all of it.
    Text("Inbox").tag(Folder.inbox).segmentBadge(.count(unread))
    // SegmentBadge: .dot | .count(Int) (drawn as "99+" above 99, 0 hides it) | .text(String)
    // sizing is a SegmentedPickerSizing, overflow a SegmentedPickerOverflow. The built-in styles
    // are AutomaticSegmentedPickerStyle and ProminentSegmentedPickerStyle.
    Text("Archive").tag(Folder.archive).segmentDisabled(isOffline)
    // Configuration is read from the environment: set it on the picker or on a container; nearest wins.
    picker
        // .automatic (default, soft tinted indicator) | .prominent (primary fill) | your own
        .segmentedPickerStyle(.prominent)
        // .intrinsic (default, hugs its labels) | .equal | .proportional (both fill the width)
        .segmentedPickerSizing(.equal)
        // .scroll (default, fading edges, reveals the selection) | .truncate
        .segmentedPickerOverflow(.truncate)
        // height and insets from theme.controls
        .controlSize(.small)
        // names the group for VoiceOver
        .accessibilityLabel("Filter")
    // A selection that matches no tag selects nothing and logs a fault. Tapping the selected segment
    // writes nothing; scrolling never changes the selection. Arrow keys move the selection while a
    // segment has keyboard focus.
    // Custom appearance: conform to ThemeSegmentedPickerStyle (a DynamicProperty, so it can read
    // @Environment). The picker keeps layout, sizing, scrolling, selection and accessibility.
    struct OutlineStyle: ThemeSegmentedPickerStyle {
        @Environment(\.designTheme) private var theme
        func makeBody(configuration: Configuration) -> some View {
            configuration.content.clipShape(Capsule())
        }
        func makeIndicator() -> some View {
            Capsule().strokeBorder(theme.colors.primary, lineWidth: theme.stroke.regular)
        }
        func makeSegment(configuration: SegmentConfiguration) -> some View {
            // SegmentedPickerSegmentConfiguration: label, isSelected, isPressed, isEnabled.
            // makeBody receives a SegmentedPickerStyleConfiguration: content
            configuration.label.font(theme.typography.control)
        }
    }

Paging:
    TitledPageView(pages, selection: $selectedID, title: \.title) { page in
        PageContent(page: page)
    }
    // TitledPageTitleAlignment: .automatic (default) | .leading | .center | .trailing | .hidden
    .titleAlignment(.automatic)
    // PaginationIndicatorStyle: .dots (default) | .bar | .hidden
    .indicatorStyle(.dots)
    // PaginationPeekDirection: .bidirectional (default) | .unidirectional | .none
    // PaginationStyle also takes fonts, colors, background and spacing; nil follows the theme
    .designPaginationStyle(.init(peekDirection: .unidirectional))
    // TitledPageSwipeHintConfig; .default and .disabled are presets
    .designSwipeHint(.init(isEnabled: true, delay: 0.6, distance: nil))

    TitledPageView(pages, selection: $selectedID, title: \.title) { page in
        PageContent(page: page)
    }
    .titleContent { context in
        Text(context.currentTitle)
    }
    .footerContent { context in
        Button("Next") { context.selectPage(context.activeIndex + 1) }
    }

The builders of `titleContent` and `footerContent` receive a `TitledPageViewContext<ID>`.
The keyed initializer adds `id: KeyPath<Element, ID>` before `title:`. `titleAlignment`,
`indicatorStyle`, `titleContent`, and `footerContent` are methods of `TitledPageView`, so call them
before any other view modifier. `titleContent` replaces the title strip and `footerContent` the indicator;
use either or both. Their builders run again as the scroll progress changes, but page content does not,
so keep them inexpensive. `context.progress` can pass either end slightly while a page rubber-bands.
Dots move closer together as pages are added; when they no longer fit, only those around the active page
are shown, with a smaller dot at each end that hides more.
The binding uses stable page IDs, never collection offsets. Identity lookup metadata is prepared
from the current collection outside scroll updates. Titles are read from live models during rendering,
including properties on `@Observable` page models. Duplicate IDs log faults and keep the first page.
`peekDirection` changes title presentation only: every mode supports navigation in both directions.
`.none` displays only the active title. Reduce Motion uses opacity transitions when
`reduceMotionUsesCrossfade` is true, including for swipe and accessibility navigation.
Crossfades construct page content on first selection and retain visited pages while their IDs remain
in the collection, preserving local state across navigation and reordering. Inactive pages stay mounted
but are hidden from interaction and accessibility; removing a page releases its local state.
`.designSwipeHint(enabled:)` changes only enablement; inherited delay and distance are preserved.
Put narrow local overrides closer to the pager than complete inherited configurations.

Carousel row (horizontal, browse-only; reveals a sliver of the next item; items fade at an edge that clips more content):
    // Identifiable convenience
    CarouselRow(apps) { app in FeaturedCard(app) }
    CarouselRow(values, id: \.self, sizing: .peek(visibleCount: 2)) { v in Card(v) }
    // the form that also passes each item's position takes an explicit id
    CarouselRow(apps, id: \.id) { app, index in IndexedCard(app, index: index) }
    CarouselRow(icons, sizing: .fixedWidth(120), snapping: .free) { i in Tile(i) }
    // stacked rows require rowHeight
    CarouselRow(apps, rows: 2, rowHeight: 180) { app in Card(app) }
    // CarouselItemSizing: .peek(visibleCount:peek:) (default, one item + sliver) | .fixedWidth(_)
    //   | .fitContent
    // CarouselSnapping: .viewAligned (default, snaps + keeps peek) | .free (momentum only)
    // rows: defaults to 1; set rowHeight whenever rows > 1

Carousel board (App-Store-style two-directional layout: vertical shelves, each scrolls horizontally):
    CarouselBoard {
        // peeking
        CarouselShelf("Featured", shelfID: "featured", items: apps) { app in FeaturedCard(app) }
        // fixed tiles + action
        CarouselShelf("Top Free", items: apps, actionLabel: "See All",
                      sizing: .fixedWidth(120), onSeeAll: { openAll() }) { app in IconTile(app) }
        CarouselShelf("Continue Watching", items: videos, rows: 2, rowHeight: 180,
                      titleFont: .title3) { video in VideoCard(video) }
        // spacing, snapping, and item positions work as in CarouselRow
        CarouselShelf("Ranked", items: apps, id: \.id, spacing: 8, snapping: .free) { app, index in
            RankedCard(app, rank: index + 1)
        }
        // different item TYPE
        CarouselShelf("Top Stories", items: stories) { story in ArticleCard(story) }
        // fully custom row
        CarouselShelf("Editor's Pick") { EditorsBanner() }
    }
    // Shelves are heterogeneous — each may carry its own item type and item view. The closure is
    // a CarouselShelfBuilder of CarouselShelfConvertible values, so `if` and `for` work in it.
    // Use unique shelfID values when titles can change or repeat; nil defaults to the title.
    // Use CarouselBoardContent (no inner ScrollView) to embed shelves in a scroll you already own.

Container:
    Container(style: .card) { content }
    // ContainerStyle: .plain | .card (default) | .elevated (shadow) | .outlined

Flip card (two-sided flashcard; one button named by the visible face; tap, activate, or Space/Return
with keyboard focus toggles it; the hidden face takes no input):
    // self-managing — tracks its own flipped state
    FlipCard {
        Text("Bonjour")
    } back: {
        Text("Hello")
    }
    FlipCard(initiallyFaceUp: false, axis: .vertical) { front } back: { back }
    // controlled — drive the face externally
    FlipCard(isFaceUp: $isFaceUp) { front } back: { back }
    // override flip timing
    FlipCard(animation: .spring(duration: 0.5)) { front } back: { back }
    // FlipAxis: .horizontal (default, sweeps left/right) | .vertical (sweeps top/bottom)
    // animation: defaults to theme.motion.standardAnimation when omitted
    // Each face is wrapped in a card surface; Reduce Motion replaces the 3D flip, and any
    // animation: override, with a short cross-fade.

Disclosure card (summary remains visible; detail expands inline):
    DisclosureCard(isExpanded: $isExpanded) { summary } detail: { detail }

Feedback:
    LoadingView()
    LoadingView("Loading…")
    EmptyStateView(title: "No results") { EmptyView() }
    EmptyStateView(title: "No results", message: "Try again.", systemImage: "magnifyingglass") {
        ThemeButton("Clear") { query = "" }
    }
    ErrorBanner("Something went wrong.")
    ErrorSection(message: "Could not load data.")
    // after the last row
    LoadMoreFooter(triggerID: hasMore ? nextCursor : nil, isLoadingMore: isLoading) { loadMore() }

Toast (transient overlay; ToastRole: .info | .success | .warning | .error):
    // standalone card
    ToastView("Saved", role: .success)
    // action is a ToastAction(title, handler:)
    ToastView("Item deleted", role: .info, action: .init("Undo") { restore() })
    // bottom, auto-dismiss 3s
    .toast("Saved", role: .success, isPresented: $showToast)
    .toast("Upload failed", role: .error, isPresented: $showError, edge: .top, duration: .seconds(5))
    .toast("Item deleted", role: .info, isPresented: $showToast,
           // actions persist until dismissed
           action: .init("Undo") { restore() })
    // custom content
    .toast(isPresented: $showToast) { ToastView("Custom", role: .info) }
    // Apply .toast to a full-bleed parent (it anchors an overlay); top/bottom placement is safe-area-aware; honors Reduce Motion; swipe-to-dismiss always on.
    // A11y: announces to VoiceOver on appear and supports the escape (two-finger scrub) gesture to dismiss.
    // Replacing a visible toast (message, role, icon) restarts its timer; a new message or role
    // is announced again. Changing duration restarts the timer; adding an action cancels it.
    // Custom content is not tracked: replacing it keeps the deadline and announces nothing.

Async state container:
    AsyncContentView(state: profileState) { profile in
        ProfileView(profile: profile)
    } loadingContent: {
        LoadingView("Loading profile")
    } errorContent: { error in
        ErrorBanner(error.localizedDescription)
    }

Chat:
    ChatBubbleView(role: .user, content: "Hello")
    // assistant content is Markdown: inline styles, plus paragraphs, lists, and code blocks as lines
    ChatBubbleView(role: .assistant, content: "Hi there")
    // the bubble itself, for custom content; ChatMessageRole: .user | .assistant | .system
    ChatBubble(role: .assistant) {
        Label("Attachment ready", systemImage: "doc")
    }
    TypingIndicatorBubbleView()
    // only the animated dots, to place inside your own container
    TypingDotsView()
    // structured-or-plain assistant bubble: renders `## ` sections when >= 2 are parsed, else falls back to plain markdown
    StructuredChatBubbleView(role: .assistant, content: llmResponse, autoPromotingHeadings: ["Summary", "Details"])
    // right-to-left reply inside a left-to-right app: lays the text out RTL, leaves bubble alignment alone
    ChatBubbleView(role: .assistant, content: rtlReply, contentLayoutDirection: .rightToLeft)

Assistant conversation UI (streaming chat feature: quick-action chips + turn log + status banners):
    // Turn model must be Identifiable & Equatable; state drives which bubble variant renders per turn
    AssistantConversationList(
        turns: turns, isInteractionEnabled: !isBusy, idleHint: "Tap an action to get started.",
        // AssistantConversationState: .idle | .streaming(String) | .complete(String) | .error(String)
        userLabel: { $0.actionLabel }, responseState: { $0.state },
        retryTitle: "Retry",
        onRetry: { retry($0.id) },
        // optional, for structured completed responses
        autoPromotingHeadings: ["Summary", "Details"],
        // optional, RTL message text in an LTR app
        contentLayoutDirection: .rightToLeft
    )
    // optional, identifies every error turn's retry button for UI automation
    .retryAccessibilityIdentifier("chat.retry")
    // Actions must be Identifiable. AssistantQuickActionState: .available | .used | .disabled
    // | .hidden
    // Overflowing chips scroll horizontally with a fading edge. Unused chips that cannot be selected
    // (disabled, isInteractionEnabled: false, or .disabled(true)) use theme.colors.disabled.
    AssistantQuickActionChipRow(
        actions: actions, isInteractionEnabled: !isBusy,
        // return .available to renew an action
        state: { actionState(for: $0) },
        label: { $0.displayName }, systemImage: { $0.systemImage }, onSelect: { run($0) }
    )
    .chipAccessibilityIdentifier { "assistant.chip.\($0.id)" }
    // Message field + send; add voiceInput for a mic that becomes stop + level ring while listening.
    // Write the live transcript into `draft`; the composer never clears it, so do that in onSend.
    ChatComposer(text: $draft, prompt: "Message") { send(draft); draft = "" }
        // blocks send and mic while the field stays editable, e.g. during a streaming reply
        .sendDisabled(isBusy)
    // .disabled(true) disables the whole composer; an active recording can still be stopped
    ChatComposer(
        text: $draft,
        voiceInput: ChatComposerVoiceInput(
            // ChatComposerVoiceState: .idle / .listening(level: 0...1) / .processing / .unavailable
            state: voiceState,
            onStart: { startDictation() }, onStop: { stopDictation() }
        )
    ) { send(draft) }
    // .quoted wraps the body in the environment locale's quotation marks
    AssistantContextCard(title: "Example item", highlight: "Label", bodyText: "The sentence this item appeared in.", bodyStyle: .quoted, footnote: "From: Reference source")
    AssistantStatusBanner(message: "The assistant is temporarily unavailable.")
    AssistantUnavailableBanner(reason: "Turn on X in Settings to use this.", settingsAction: .init(title: "Open Settings", action: { openSettings() }))
    AssistantUpgradeNotice(message: "Upgrade to Premium for unlimited assistant help.", upgradeTitle: "Upgrade", onUpgrade: { presentPaywall() })
    AssistantLimitPromptCard(message: "You've reached today's limit.", supportingText: "Upgrade for unlimited help.", primaryActionTitle: "Upgrade", secondaryActionTitle: "Not now", onPrimaryAction: { presentPaywall() }, onSecondaryAction: { dismiss() })
    AssistantDisclaimerFooter(text: "AI responses can be inaccurate. Always double-check important information.")
    TypewriterReveal(text: streamingResponse, charactersPerSecond: 60) { revealed in
        ChatBubbleView(role: .assistant, content: revealed)
    }

Structured messages retain an observable presentation model for the view's lifetime. A lifecycle task
prepares Markdown only when the content, role, typing state, promoted labels, or section threshold changes.
Until preparation finishes, the current source text is shown without stale content from an earlier request.
Unrelated parent updates reuse the prepared sections or attributed fallback. Parsing preserves the
original Markdown fallback when there is a nonempty preamble or an unclosed code fence.
Bare labels are promoted only at line starts, followed by whitespace and an uppercase or non-ASCII
letter. Labels embedded in prose stay untouched. Headings inside code fences stay body text.
`StructuredMessageParser.Section.id` is a deterministic `String` built from heading and duplicate
occurrence; manual construction uses `Section(id:title:body:)` with caller-owned identity.
Repeated headings remain distinct. Keep the source message when `sections(from:)` returns `nil`.
Typewriter deadlines survive streaming extensions; disappearing pauses the schedule. Reduce Motion
and VoiceOver display the complete current target immediately.

Modifiers:
    // rounded card with border
    .designCardSurface()
    // card without border
    .designCardSurface(showStroke: false)
    // pill surface
    .designCapsuleSurface()
    // selected state
    .designCapsuleSurface(isSelected: true)
    // text field background
    .designInputSurface()
    // full-width rounded notice/banner/error card
    .designNoticeCard(background: theme.colors.error)
    // capsule-pill insets, height, and hit region; follows .controlSize(_:)
    .designPillMetrics()
    // font + color from theme
    .designTextStyle(.headline)
    // text roles: .title | .headline | .body | .secondary | .caption | .error
    // full type scale (font only, no color); one slot per Typography member (base slots + weight ladder)
    .typography(.title3Semibold)
    // card surface with a selected state: primary outline, selected trait, Reduce Transparency aware
    .designSelectableCardSurface(isSelected: true)
    // glass on iOS/macOS 26+, .ultraThinMaterial below; shape is an AdaptiveSurfaceShape
    .designAdaptiveSurface()
    .designAdaptiveSurface(interactive: true, shape: .circle)
    .designAdaptiveSurface(shape: .capsule, fallbackBorderColor: .white)
    // Reduce Transparency uses regular material; compatibility mode uses a material fallback.
    // cornerRadius applies to .roundedRectangle; fallbackBorderWidth defaults to theme.stroke.thin.
    // .glass button on 26+, .bordered below; honors UIDesignRequiresCompatibility
    .designAdaptiveButtonStyle(prominent: true)
    // sweep highlight across skeleton content (see "Reading Tokens in Custom Views")
    .designGhostShimmer()
    // at a scene's root, for apps that switch between LTR and RTL without relaunching
    .interfaceLayoutDirection(.rightToLeft)

Control tokens (`theme.controls`):
    // visual height and content insets for a ControlSize read from the environment
    let metrics = theme.controls.metrics(for: controlSize)
    label
        .padding(.horizontal, metrics.horizontalInset)
        .padding(.vertical, metrics.verticalInset)
        .frame(minHeight: metrics.height)
        .opacity(theme.controls.opacity(isEnabled: isEnabled, isPressed: configuration.isPressed))
    // smallest interactive side, independent of the visual height
    theme.controls.minimumHitTarget
    // default heights: .mini 24, .small 32, .regular 44, .large 52, .extraLarge 60
    // override any of them:
    DefaultTheme(controls: DefaultControls(
        minimumHitTarget: 48,
        small: ControlMetrics(height: 36, horizontalInset: 12, verticalInset: 6)
    ))

`ThemeButton`, `ThemeButtonStyle`, `PillChip`, `ActionPill`, `.designPillMetrics()`, and
`SegmentedPicker` follow `.controlSize(_:)`.

Motion tokens (`theme.motion`):
    // color, opacity, and other simple state changes
    theme.motion.animation(reducingMotion: reduceMotion)
    // content that travels between resting positions, such as a selection indicator
    theme.motion.selectionAnimation(reducingMotion: reduceMotion)
    // override with any Animation
    DefaultMotion(standardAnimation: .smooth, selectionAnimation: .bouncy)

Both helpers return `reducedMotionAnimation` under Reduce Motion. A custom `Motion` must supply
only `standardAnimation`; the other tokens have defaults.

### Common Patterns

Filter chip group (wrapping; use a horizontal ScrollView + HStack instead for a single scrolling line):
    FlowLayout(spacing: theme.spacing.oneUnit, lineSpacing: theme.spacing.oneUnit) {
        ForEach(filters) { f in
            PillChip(f.label, isSelected: selected == f) { selected = f }
        }
    }

Themed text field:
    // labeled, with validation text
    TextInputField("Email", text: $email, errorMessage: emailError)
    // bare field on the input surface
    TextField("Email", text: $email)
        .padding(theme.spacing.oneAndHalfUnits)
        .designInputSurface()

Async screen with pagination:
    AsyncContentView(state: viewModel.state) { items in
        LazyVStack {
            ForEach(items) { ListRow($0.title, subtitle: $0.detail) }
            LoadMoreFooter(triggerID: viewModel.nextCursor, isLoadingMore: viewModel.isLoadingMore) {
                viewModel.loadMore()
            }
        }
    } loadingContent: { LoadingView() } errorContent: { ErrorBanner($0.localizedDescription) }

Loading / empty / content:
    if isLoading { LoadingView("Fetching…") }
    else if items.isEmpty { EmptyStateView(title: "Nothing here yet", systemImage: "tray") {
        ThemeButton("Refresh") { load() }
    }}
    else {
        List(items) { item in
            ListRow(item.title, subtitle: item.detail)
        }
    }

Use the showcase for reference, not reuse:
    // Good: copy interaction patterns from ComponentShowcase into app code using Components APIs.
    // Good: host `ShowcaseRootView()` in a scratch/debug app target to browse every component live.
    // Avoid: importing ComponentShowcase into the shipping app target.

### Accessibility & Localization

- Components include VoiceOver support out of the box (labels, traits, hidden decorations, Reduce Motion, adjustable/scroll actions on paged controls). `SegmentedPicker` segments are buttons read with the caller's label, the badge as the value and the selected trait; scrolling an overflowing picker never changes its selection.
- `ConfirmToolbarButton` pins to the trailing edge on iOS 27+ (`.topBarPinnedTrailing`, falling back to `.topBarTrailing`) and uses `.confirmationAction` elsewhere; `DismissToolbarButton` uses `.cancellationAction` on every platform.
- Buttons a component renders internally take optional automation identifiers and hints, since you cannot apply modifiers to them. Set them with methods of the component: `DismissToolbarButton { … }.accessibilityIdentifier("sheet.close").accessibilityHint("Discards changes")`, the same two on `ConfirmToolbarButton`, and `.retryAccessibilityIdentifier(_:)` / `.retryAccessibilityHint(_:)` on `AssistantConversationList`. `nil` (the default) keeps the system's own identifier. Hints are rendered verbatim, so pass localized text.
- The package localizes only its own chrome (dismiss button, loading/typing announcements, error prefix, paginator + clear-search labels, the segmented picker's dot-badge value, the menu picker's labels and hint, questionnaire Back/Next/Done/Skip/Optional/progress labels, chat-composer placeholder, field name + send/voice button labels, floating action expanded/collapsed states) via a String Catalog in `Bundle.module`; supported locales are translated and validated in CI.
- Content you pass in is rendered verbatim and is your app's responsibility to localize: `ThemeButton` titles, `SearchBar` and `ChatComposer` placeholders, `SelectionNode` titles, `TextInputField` titles and messages, `QuestionnaireQuestion` prompts/details/option titles/unit labels/boolean titles, `ListRow` text, `AvatarView` names, `ConfirmToolbarButton` accessibility label. Pass already-localized values (e.g. `String(localized:)`).

### Do Not

- Don't import only `DesignSystem` when you need views — `Components` is a separate SPM product.
- Don't import `ComponentShowcase` into production targets — it is a demo/reference layer.
- Don't access `theme.colors` or `theme.typography` outside @MainActor — they are @MainActor-isolated.
- Don't skip `.designTheme()` — a default exists but won't match your brand.
- Don't give two `MenuPicker` items the same `id:` value — the later one is left out.
- Don't leave a `SegmentedPicker` segment without a tag of the selection's type — it is shown disabled and logged as a fault. Views inside a `ForEach` are tagged with the element's identity automatically.
- Don't hand-roll a title-above-field form input or a settings row — use `TextInputField` and `ListRow`.
- Don't rely on a numeric keyboard to filter text — apply `.numericInput(text:)` with the field's binding.
- Don't use a default-off switch as a required boolean answer — use `.boolean(trueTitle:falseTitle:)` so unanswered remains distinct from false.
- Don't nest `QuestionnaireView` inside another vertical `ScrollView` — it owns its scroll; give it a fixed-height slot such as a navigation destination.
- Don't put reusable shipping components in the showcase target — promote them into `Components` first.
- Don't give ExpandableFloatingActionButton an unbounded presentation area — give it a finite frame so overflowing actions can scroll.
- Don't pass a String literal to ThemeButton's @ViewBuilder init — use the String convenience init.
- Don't pass unlocalized literals as component content (titles, placeholders, accessibility labels) — these are rendered verbatim, so localize them on your side.
- Don't nest `CarouselRow` inside another horizontal `ScrollView` — it measures its own finite width to size items, which an unbounded horizontal proposal can't provide. It works in any finite-width slot, including a flexible `HStack` slot next to fixed siblings.
- Don't nest `CarouselBoard` inside another vertical `ScrollView` — it owns its own scroll. Use `CarouselBoardContent` to embed shelves in a scroll you already manage.
- User bubbles stay on the right and replies stay on the left in both interface directions. Set `contentLayoutDirection` to override the inherited reading direction for a single message. Use `ChatMessageRole.assistant.horizontalAlignment(in: layoutDirection)` for a stack containing a reply and its accessories.
- Don't reimplement a streaming chat feature (turn log, quick-action chips, status banners, message field) from scratch — compose `AssistantConversationList`, `AssistantQuickActionChipRow`, `AssistantContextCard`, `AssistantUnavailableBanner`, `AssistantUpgradeNotice`, and `ChatComposer` instead; they're generic over your own turn/action model.
- Don't let users type while `ChatComposer` is listening — it pauses editing for you; keep writing the live transcript into the text binding and let them edit after recognition stops.
```

---

## Section Reference

| Section | Why it matters |
|---|---|
| **Package identity** | Prevents the AI from suggesting wrong import names or assuming UIKit availability |
| **Architecture decisions** | Keeps the AI from putting production code in `ComponentShowcase` or importing the wrong product |
| **Theme setup** | Without this, the AI may tell you to skip `.designTheme()` and get a mis-styled UI |
| **Reading tokens** | The `@MainActor` callout prevents concurrency errors in Swift 6 projects |
| **Component reference** | Gives the AI exact initializer signatures so it generates code that compiles |
| **Common patterns** | Idiomatic examples prevent the AI from inventing plausible-but-wrong usage |
| **Do not** | Anti-patterns that produce non-compiling or poorly-branded results |

### Paging swipe hint persistence

`TitledPageView` automatically plays its swipe hint once per host app installation,
shared across instances and app launches. It records playback when the animation begins;
disabled hints, Reduce Motion, and single-page collections do not consume it.
