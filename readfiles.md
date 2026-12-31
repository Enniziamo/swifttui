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
    Sparkline.swift       Feature 5: compact trend bar widget
    Scrollbar.swift       Feature 6: scroll position indicator widget
  swifttuiDemo/
    main.swift            Runnable demo executable
examples/
  README.md                     Step-by-step guide and run commands
  01_basics.swift               Step 1: geometry, styles, Paragraph
  02_layout_and_widgets.swift   Step 2: Block, Button, List, Frame, layouts
  03_progress_and_navigation.swift  Step 3: Gauge and Tabs
  04_table_data.swift           Step 4: Table
  05_charts_and_scrolling.swift Step 5: Sparkline and Scrollbar
  06_terminal_input.swift       Step 6: TerminalInput, Key, Event
  07_full_dashboard.swift       Step 7: composed stateful dashboard
Tests/
  swifttuiTests/
    swifttuiTests.swift       Tests for core types and widgets
    FeatureTests.swift        Tests for the six features and helpers
```

## Feature index

| # | File | Main type(s) | Purpose |
|---|------|--------------|---------|
| 1 | `Gauge.swift` | `Gauge` | Horizontal progress bar with label or percentage overlay |
| 2 | `Tabs.swift` | `Tabs` | Selectable horizontal tab bar |
| 3 | `TerminalInput.swift` | `TerminalInput` | Decodes raw terminal bytes/ANSI sequences into `Key`/`Event` |
| 4 | `Table.swift` | `Table` | Aligned tabular data with optional header and separator |
| 5 | `Sparkline.swift` | `Sparkline` | Compact block-character bar graph for numeric trends |
| 6 | `Scrollbar.swift` | `Scrollbar`, `ScrollbarOrientation` | Vertical or horizontal scroll thumb/track indicator |

## Build and configuration files

### `Package.swift`
Swift Package Manager manifest (`swift-tools-version: 6.3`, Swift 6 language mode).
Defines three targets and two products:
- Library product `swifttui` (target `swifttui`).
- Executable product `swifttui-demo` (target `swifttuiDemo`, depends on `swifttui`).
- Test target `swifttuiTests`, depends on `swifttui`.

No external package dependencies are used; everything relies on Foundation and
the Swift standard library (plus the Swift Testing framework in tests).

### `README.md`
Project overview, installation instructions, usage examples (Paragraph, Style,
List, Block, Gauge, Tabs, Table, Sparkline, Scrollbar, TerminalInput), architecture
table, development commands (`swift build`, `swift test`, `swift run swifttui-demo`),
and roadmap.

### `readfiles.md`
This file — a file-by-file explanation of the project, including the feature index,
public API overview, rendering conventions, and instructions for extending the library.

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
- **Base widgets**: `Block` (bordered container with title and alignment; renders
  its child widget inside the border), `Paragraph` (text with alignment and ANSI
  styling), `Button` (styled label with `onPress` closure), and `List` (items with
  a highlighted `selectedIndex`).
- **Layout helpers**: `verticalLayout` and `gridLayout`, which measure rendered
  widget output to compute the occupied `Rect`.
- **Frame**: `Frame` with `renderBackground()` for styled blank screen space.
- **Events**: `Key` (arrows, enter, esc, characters, backspace, delete, tab,
  home, end, unknown) and `Event` (`.key`, `.resize`, `.unknown`).
- **Extensions and examples**: default colors, `Style.primaryBackground`,
  `Style.primaryText`, `Widget.styledRender`, `borderedParagraph`,
  `centeredText`.

Base widgets delegate ANSI formatting to `StyleRenderer.apply` so styling is
consistent across the whole library. The closing comment lists the public API
types declared across all source files.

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

### `Sparkline.swift` — Feature 5: Compact trend bars
Defines the `Sparkline` widget for visualizing a sequence of `Double` values in
a single row of block-element bars (`▁▂▃▄▅▆▇█` by default):
- `values` holds one data point per column, from left to right.
- `maximum` optionally sets the scale; when `nil`, the largest value is used.
- `symbols` orders the bar characters from lowest to highest; an empty array
  falls back to the default eight block symbols.
- `style` is applied to the whole rendered line via `StyleRenderer.apply`.

Negative, `nan`, and infinite values are treated as zero; values are clamped to
`0...maximum`. A zero scale (for example, all values are zero) uses the lowest
symbol instead of dividing by zero. Data longer than `rect.width` is clipped,
shorter data is padded with spaces, and rows beyond the first are blank.

### `Scrollbar.swift` — Feature 6: Scroll position indicator
Declares `ScrollbarOrientation` (`.vertical`, `.horizontal`) and the `Scrollbar`
widget for showing a thumb's position within a scrollable content area:
- `contentLength`, `viewportLength`, and `position` describe the scroll state.
- The thumb length is proportional to `viewportLength / contentLength`, clamped
  to at least one cell and at most the track length. When the viewport covers
  all content, the thumb fills the whole track.
- The thumb offset is derived from `position` relative to the scrollable range
  (`contentLength - viewportLength`) and clamped so the thumb stays in bounds.
- `trackSymbol` defaults to `│` (vertical) or `─` (horizontal); `thumbSymbol`
  defaults to `█`. `style` and `thumbStyle` color the track and thumb.

A vertical scrollbar draws in the first column of `rect` with remaining columns
blank; a horizontal scrollbar draws in the first row with remaining rows blank.
Both merge adjacent equal-style cells with `StyleRenderer.render` so ANSI output
stays compact, and both return `""` for an empty rect.

## Demo executable (`Sources/swifttuiDemo/`)

### `main.swift`
A runnable showcase (`swift run swifttui-demo`) that prints examples of the core
API (`Rect`, `Point`, `Size`, `Style`, `Color`, `Modifier`, `Constraint`,
`Alignment`, `Paragraph`, `List`, `Key`, `Event`) and then demonstrates all six
features:
1. `Gauge` — progress bar with a custom label.
2. `Tabs` — selected tab among three titles.
3. `TerminalInput` — parsing raw ANSI input into `Event` values.
4. `Table` — header and two body rows.
5. `Sparkline` — trend bars with magenta styling.
6. `Scrollbar` — vertical thumb positioned at 15/100 with a 25-line viewport.

## Step-by-step examples (`examples/`)

Seven standalone Swift scripts teach the library progressively. Each file has
top-level code, so one file is compiled at a time against the built library
(`swift build`, then `swiftc -swift-version 6 -I .build/debug -L .build/debug
-lswifttui examples/<file>.swift -o /tmp/example`); `examples/README.md` gives
the exact commands and a walkthrough of each step:

1. `01_basics.swift` — `Rect`, `Point`, `Size`, `Constraint`, `Style`, `Paragraph`,
   and `StyleRenderer.visibleLength`.
2. `02_layout_and_widgets.swift` — `Block` wrapping a `List`, `Button` action
   closures, `Frame`, `verticalLayout`, and `gridLayout`.
3. `03_progress_and_navigation.swift` — `Gauge` labels/percentages and `Tabs`
   selection and clipping.
4. `04_table_data.swift` — `Table` column sizing, truncation, and borders.
5. `05_charts_and_scrolling.swift` — `Sparkline` scaling/custom symbols and
   vertical/horizontal `Scrollbar` states.
6. `06_terminal_input.swift` — `TerminalInput.parse`/`parseKeys`, `Key`/`Event`,
   UTF-8, and incomplete escape sequences.
7. `07_full_dashboard.swift` — a stateful UI composing a custom `Widget` from
   `Tabs`, `Gauge`, `Sparkline`, `Table`, `Block`, `Scrollbar`, and `TerminalInput`.

## Test files (`Tests/swifttuiTests/`)

Both files use the Swift Testing framework (`import Testing`, `@Test`, `#expect`)
and import the library with `@testable import swifttui`.

### `swifttuiTests.swift`
Original test suite for the core library: geometry types, constraint resolution,
ANSI codes, styles, `Paragraph`, `Button`, `List`, `Block`, `Key`, `Event`, and
alignment offsets.

### `FeatureTests.swift`
Tests for all six features and supporting changes:
- `Gauge` percentage/fill output, ratio clamping, and empty-rect handling.
- `Tabs` selected styling, width clipping, and index clamping.
- `TerminalInput` arrows, control keys, Home/End/Delete, resize reports, UTF-8
  decoding, and incomplete escape sequences.
- `Table` header and row output, width clipping, and empty-rect handling.
- `Sparkline` symbol scaling, width clipping and height padding, invalid values
  with custom symbols, and empty rect/data handling.
- `Scrollbar` vertical thumb position/size, horizontal rendering, position and
  viewport clamping, and empty-rect handling.
- `Block` child rendering, `StyleRenderer.visibleLength`, and the `Key.home` /
  `Key.end` cases.

Helpers at the bottom of the file: `plainLines(_:)` strips ANSI codes and drops
the trailing empty line from a render, and `stripANSI(_:)` removes CSI sequences
so tests can inspect printable characters.

## Public API at a glance

- **Geometry & layout**: `Point`, `Size`, `Rect`, `Constraint`, `Direction`,
  `Alignment`, `verticalLayout`, `gridLayout`, `Frame`
- **Styling**: `Color`, `Modifier`, `Style`, `StyleRenderer`
- **Widgets**: `Widget`, `AnyWidget`, `Block`, `Paragraph`, `Button`, `List`,
  `Gauge`, `Tabs`, `Table`, `Sparkline`, `Scrollbar`
- **Input**: `Key`, `Event`, `TerminalInput`, `ScrollbarOrientation`
- **Convenience**: `Style.primaryBackground`, `Style.primaryText`,
  `Widget.styledRender`, `borderedParagraph`, `centeredText`

All public types are value types (`struct`/`enum`) conforming to `Sendable` so
they can be shared safely across Swift 6 concurrency domains.

## Rendering conventions

Every widget follows the same set of rules:
1. Implement `Widget.render(in rect: Rect) -> String` and treat `rect.width` and
   `rect.height` as hard upper bounds (clamp with `Swift.max(0, ...)` and return
   `""` when either dimension is zero).
2. Produce one line per row of `rect`, terminated by `"\n"`; fill unused space
   with spaces so lines have a predictable width.
3. Route ANSI codes through `StyleRenderer` (`apply` or `render`) and always end
   styled runs with the reset sequence `\u{001B}[0m`.
4. Merge adjacent cells with the same `Style` into a single run to keep escape
   sequences compact.
5. Clamp caller-supplied indices, ratios, and positions during rendering rather
   than trapping on out-of-range input.

## Extending the library

To add a new widget:
1. Create `Sources/swifttui/<WidgetName>.swift` with a `public struct` (or
   `enum`) conforming to `Widget`, using `public let` configuration properties
   and an `init` with sensible defaults.
2. Implement `render(in:)` following the rendering conventions above, using
   `StyleRenderer` for ANSI output.
3. Add tests under `Tests/swifttuiTests/FeatureTests.swift` covering normal
   output, clipping, and empty-rect behavior.
4. Showcase the widget in `Sources/swifttuiDemo/main.swift` and add a numbered
   script under `examples/` (then describe it in `examples/README.md`).
5. Document it in `README.md` and this file (including the package layout,
   feature index, and step-by-step examples section).
6. Update the public API export comment at the bottom of `swifttui.swift`.

## How the pieces fit together

A typical flow is: `TerminalInput` decodes terminal input into `Key`/`Event`
values -> application state selects widgets and styles -> widgets such as
`Paragraph`, `List`, `Gauge`, `Tabs`, `Table`, `Sparkline`, and `Scrollbar`
render into a `Rect` (optionally wrapped in a `Block` or positioned with layout
helpers) -> `StyleRenderer` produces ANSI escape sequences -> the resulting
string is written to the terminal.

Build, test, and run the demo with `swift build`, `swift test`, and
`swift run swifttui-demo`.
