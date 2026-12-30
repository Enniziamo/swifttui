# readfiles.md — Guide to the Program Files

This document explains every file in the `swifttui` repository: what it does, what
it declares, and how it fits into the package. `swifttui` is a Swift 6 terminal
user interface (TUI) library inspired by Ratatui; widgets render to strings that
may contain ANSI escape codes.

## Package layout

```
Package.swift
README.md
readfiles.md
.vscode/launch.json
.gitignore
Sources/
  swifttui/
    swifttui.swift        Core library (geometry, styling, base widgets, layouts, events)
    StyleRenderer.swift   Shared ANSI escape-code rendering helper
    Gauge.swift           Feature 1: progress bar widget
    Tabs.swift            Feature 2: selectable tab bar widget
    TerminalInput.swift   Feature 3: raw terminal input parser
    Table.swift           Feature 4: tabular data widget
  swifttuiDemo/
    main.swift            Runnable demo executable
Tests/
  swifttuiTests/
    swifttuiTests.swift       Tests for core types and widgets
    FeatureTests.swift        Tests for the four features and helpers
```

## Build and configuration files

### `Package.swift`
Swift Package Manager manifest (`swift-tools-version: 6.3`, Swift 6 language mode).
Defines three targets and two products:
- Library product `swifttui` (target `swifttui`).
- Executable product `swifttui-demo` (target `swifttuiDemo`, depends on `swifttui`).
- Test target `swifttuiTests`, depends on `swifttui`.

No external package dependencies are used; everything relies on Foundation and
the Swift standard library.

### `README.md`
Project overview, installation instructions, usage examples (Paragraph, Style,
List, Block), architecture table, development commands (`swift build`,
`swift test`, `swift run swifttui-demo`), and roadmap.

### `readfiles.md`
This file — an explanation of all program files in the project.

### `.vscode/launch.json`
VS Code debug configurations for launching the `swifttui-demo` executable in
Debug and Release modes using the Swift extension.

### `.gitignore`
Ignores SwiftPM build artifacts (`.build`, `Packages`, `DerivedData`) and OS/editor
metadata.

## Library source files (`Sources/swifttui/`)

### `swifttui.swift`
The core of the library, organized into marked sections:
- **Core geometry**: `Point`, `Size`, `Rect` (with `zero`, `isEmpty`, `point`,
  `size`, `union`, `contains`).
- **Layout constraints**: `Constraint` (`.percentage`, `.pixels`, `.min`, `.max`,
  `.unbounded`) with `resolve(in:)`, `Direction`, and `Alignment` with
  `offset(in:total:)`.
- **Styling**: `Modifier` (bold, dim, italic, underline, blink, reverse,
  concealed, crossedOut) with ANSI prefixes, `Color` (16 standard/bright ANSI
  colors), and `Style` (foreground, background, modifier, plus convenience
  presets).
- **Widget protocol**: `Widget` (`render(in rect: Rect) -> String`) and the
  type-erased wrapper `AnyWidget`.
- **Base widgets**: `Block` (bordered container with title and alignment; now
  renders its child widget inside the border), `Paragraph` (text with alignment
  and ANSI styling), `Button` (styled label with `onPress` closure), and `List`
  (items with a highlighted `selectedIndex`).
- **Layout helpers**: `verticalLayout` and `gridLayout`, which measure rendered
  widget output to compute the occupied `Rect`.
- **Frame**: `Frame` with `renderBackground()` for styled blank screen space.
- **Events**: `Key` (arrows, enter, esc, characters, backspace, delete, tab,
  home, end, unknown) and `Event` (`.key`, `.resize`, `.unknown`).
- **Extensions and examples**: default colors, `Style.primaryBackground`,
  `Style.primaryText`, `Widget.styledRender`, `borderedParagraph`,
  `centeredText`.

Base widgets delegate ANSI formatting to `StyleRenderer.apply` so styling is
consistent across the whole library.

### `StyleRenderer.swift`
Shared utility for ANSI output, introduced with the new features:
- `StyleRenderer.prefix(for:)` builds the ANSI code prefix for a `Style`.
- `StyleRenderer.apply(_:style:)` wraps text in style codes plus a reset.
- `StyleRenderer.render(_:)` renders styled text segments, merging adjacent
  segments that share a style to keep escape sequences compact.
- `StyleRenderer.visibleLength(of:)` counts printable characters while ignoring
  CSI escape sequences, used by `Block` to pad borders and by tests.

### `Gauge.swift` — Feature 1: Progress display
Defines the `Gauge` widget for showing a ratio (`0.0...1.0`) as a horizontal
bar. Configurable properties include `label`, `filledStyle`, `unfilledStyle`,
`labelStyle`, `filledChar`, `unfilledChar`, and `showPercentage`. The ratio is
clamped during rendering, the bar is clipped to the rect width, and a centered
label (or automatic percentage) is overlaid on top of the filled/unfilled cells.

### `Tabs.swift` — Feature 2: Tab bar
Defines the `Tabs` widget for displaying selectable tab titles joined by a
configurable `divider`. The active tab (`selectedIndex`, clamped to a valid
index) uses `selectedStyle`; other tabs and dividers use `style`. Titles are
clipped to the available width so rendering never overflows the rect.

### `TerminalInput.swift` — Feature 3: Terminal input parsing
Defines `TerminalInput`, which decodes raw terminal bytes or strings into
`Event` and `Key` values:
- `parse(_ bytes: [UInt8]) -> [Event]` and `parse(_ input: String) -> [Event]`
- `parseKeys(_ bytes: [UInt8]) -> [Key]` and `parseKeys(_ input: String) -> [Key]`

Handles control bytes (Enter, Tab, Backspace, Esc), CSI and SS3 arrow keys,
Home/End/Delete sequences (`ESC[H`, `ESC[F`, `ESC[1~`, `ESC[3~`, `ESC[4~`,
`ESC[7~`, `ESC[8~`), window-size reports (`ESC[8;<cols>;<rows>t` -> `.resize`),
printable ASCII, and multi-byte UTF-8 characters. Incomplete escape sequences
degrade gracefully to `.esc`.

### `Table.swift` — Feature 4: Tabular data
Defines the `Table` widget for displaying rows of text in aligned columns with
an optional header row and header separator line. Column widths are computed
from headers and row content and shrunk proportionally (largest first) to fit
the rect width, with remaining space given to the last column. Cells are
padded or truncated to fit their column, and rendering never exceeds `rect.width`
or `rect.height`. Configurable properties include `style`, `headerStyle`,
`separatorStyle`, `columnSpacing`, and `showHeaderSeparator`.

## Demo executable (`Sources/swifttuiDemo/`)

### `main.swift`
A runnable showcase (`swift run swifttui-demo`) that prints examples of the core
API (`Rect`, `Point`, `Size`, `Style`, `Color`, `Modifier`, `Constraint`,
`Alignment`, `Paragraph`, `List`, `Key`, `Event`) and then demonstrates the four
features: rendering a `Gauge`, rendering `Tabs`, parsing raw terminal input with
`TerminalInput`, and rendering a `Table`.

## Test files (`Tests/swifttuiTests/`)

Both files use the Swift Testing framework (`import Testing`, `@Test`, `#expect`).

### `swifttuiTests.swift`
Original test suite for the core library: geometry types, constraint resolution,
ANSI codes, styles, `Paragraph`, `Button`, `List`, `Block`, `Key`, `Event`, and
alignment offsets.

### `FeatureTests.swift`
Tests for the four features and supporting changes:
- `Gauge` percentage/fill output, ratio clamping, and empty-rect handling.
- `Tabs` selected styling, width clipping, and index clamping.
- `TerminalInput` arrows, control keys, Home/End/Delete, resize reports, UTF-8
  decoding, and incomplete escape sequences.
- `Table` header and row output, width clipping, and empty-rect handling.
- `Block` child rendering, `StyleRenderer.visibleLength`, and the new `Key.home` /
  `Key.end` cases.

## How the pieces fit together

A typical flow is: `TerminalInput` decodes terminal input into `Key`/`Event`
values -> application state selects widgets and styles -> widgets such as
`Paragraph`, `List`, `Gauge`, `Tabs`, and `Table` render into a `Rect` (optionally
wrapped in a `Block` or positioned with layout helpers) -> `StyleRenderer`
produces ANSI escape sequences -> the resulting string is written to the
terminal.
