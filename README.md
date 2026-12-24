# SwiftUIComponents

Themeable, cross-platform SwiftUI building blocks targeting **macOS 15**, **iOS 18**, and **Mac Catalyst 18**. The package ships four SwiftPM library products: `DesignSystem` (tokens), `Components` (reusable views and modifiers), `SwiftUIComponentsDynamic` (one dynamic image vending both, for apps whose own modules are dynamic frameworks), and `ComponentShowcase` (example screens).

## AI integration

For work in a consuming app, use the [SwiftUIComponents integration skill](skills/swiftuicomponents/SKILL.md) to choose components and apply the active theme. To install it locally, copy `skills/swiftuicomponents` into your agent’s skills directory.

## Libraries

| Library | Purpose |
|---|---|
| **DesignSystem** | Spacing, radius, stroke, control, motion, color, and typography token protocols with sensible defaults. Inject a custom `Theme` to rebrand the entire component set. |
| **Components** | Production-ready views and modifiers built on `DesignSystem` — buttons, text fields, pickers, list rows, avatars, progress, badges, cards, containers, paging, carousels, chat UI, and feedback states. |
| **SwiftUIComponentsDynamic** | `DesignSystem` + `Components` as a single dynamic library. Link it instead of the two static products when your own modules are dynamic frameworks (see `docs/ai-integration.md`). |
| **ComponentShowcase** | Showcase screens with live controls for every component; host `ShowcaseRootView()` in a scratch app to browse them. Treat this as a demo/reference target, not a dependency for production app code. |

## Architecture

- `DesignSystem` owns tokens, default token implementations, and theme environment wiring.
- `Components` depends on `DesignSystem` and owns reusable production-facing views, modifiers, and helper protocols.
- `ComponentShowcase` depends on `Components` and `DesignSystem` and exists for demos, previews, and exploration only.
- Apply `.designTheme(...)` near the root of a hierarchy and let components read the active theme from `@Environment(\.designTheme)`.

## Installation

Add the package to your project via Xcode or `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/maniramezan/SwiftUIComponents.git", from: "0.31.1"),
]
```

Then add the libraries you need to your target. Most apps should depend on `DesignSystem` and `Components`, but not `ComponentShowcase`:

```swift
.target(
    name: "MyApp",
    dependencies: [
        .product(name: "DesignSystem", package: "SwiftUIComponents"),
        .product(name: "Components", package: "SwiftUIComponents"),
    ]
)
```

## Quick Start

```swift
import Components
import DesignSystem
import SwiftUI

struct ContentView: View {
    @State private var query = ""

    var body: some View {
        VStack {
            SearchBar(text: $query, placeholder: "Search components")
            ThemeButton("Submit", variant: .primary) {
                // handle tap
            }
        }
        .designTheme(DefaultTheme())
    }
}
```

## Accessibility & Localization

Components ship with VoiceOver support built in — labels, traits, hidden decorative
elements, Reduce Motion handling, and adjustable/scroll actions on the paged
controls. The package localizes its **own** chrome (the dismiss button,
loading/typing announcements, chat speaker names, the default search and chat-composer
placeholders, chat-composer field name and send/voice button labels, error prefixes, paginator and
clear-search labels, the segmented picker's dot-badge value, the menu picker's labels and hint, questionnaire navigation and progress labels, floating action expansion states)
through a String Catalog resolved from `Bundle.module`; supported locales are
translated in `Sources/Components/Resources/Localizable.xcstrings` and validated
in CI.

**Content you pass in is your responsibility to localize.** Strings such as a
`ThemeButton` title, a `SearchBar` or `ChatComposer` placeholder, `SelectionNode` titles, or a
`ConfirmToolbarButton` accessibility label are rendered verbatim — pass already-localized
values (e.g. `String(localized:)`) so they read correctly in every language and to
VoiceOver.

## AI-Assisted Integration

When using Claude Code or another AI assistant to build with SwiftUIComponents, add a project-level `CLAUDE.md` so the AI understands the library's current API surface and package architecture. A ready-made snippet covering imports, theme setup, package layering, reusable component usage, and anti-patterns is available in [`docs/ai-integration.md`](docs/ai-integration.md).

## Build & Test

```bash
swift build -Xswiftc -warnings-as-errors   # compile with warnings as errors
swift test --parallel --skip ComponentSnapshot                         # run the test suite
swift test --parallel --skip ComponentSnapshot --enable-code-coverage  # generate coverage data
swift format lint --strict Sources Tests     # check formatting
./Scripts/validate.sh                        # macOS checks (format, strings, doc comments, build, tests)
```

Building requires Xcode 27.1 or later. CI also compiles the package for iOS Simulator and Mac Catalyst:

```bash
xcodebuild build -scheme SwiftUIComponents-Package -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
xcodebuild build -scheme SwiftUIComponents-Package -destination 'generic/platform=macOS,variant=Mac Catalyst' CODE_SIGNING_ALLOWED=NO
```

The `ComponentSnapshot` tests only render documentation images and always exit non-zero in record mode, so test runs skip them.

## Documentation

DocC documentation is built and published automatically on every push to `main`. To build locally:

```bash
swift package generate-documentation --target DesignSystem --warnings-as-errors
swift package generate-documentation --target Components --warnings-as-errors
```

All public symbols must have `///` doc comments; CI enforces this with `Scripts/check-doc-comments.py`, and DocC's `--warnings-as-errors` catches broken symbol links.

## CI

GitHub Actions run fast validation on every PR and deeper documentation publishing on `main`:

- **CI** (`build.yml`) — format lint, build (warnings-as-errors), test, iOS Simulator and Mac Catalyst compile checks, DocC validation, and coverage checks on every PR and push to `main`.
- **Documentation** (`docs.yml`) — on `main` pushes, renders component snapshots, builds DocC for both targets, and deploys to GitHub Pages.

PRs must keep changed executable source lines at or above 80% coverage. Pushes to
`main` also run the full source coverage baseline so the first public series does
not regress below the current package-wide test signal while new behavior is added.

## Contributing

Read [`AGENTS.md`](AGENTS.md) for coding standards, documentation requirements, testing expectations, and PR guidelines. Key rules:

- Every public symbol needs a `///` doc comment.
- Every change needs tests (`swift test --skip ComponentSnapshot`).
- Put comments on separate lines, including documentation examples.
- Run `./Scripts/format.sh` before committing; it enforces comment placement and runs `swift format`.
- Warnings are treated as errors in CI.

## License

See [LICENSE](LICENSE) for details.
