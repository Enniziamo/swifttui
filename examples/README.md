# Step-by-step examples

This folder contains ten standalone Swift scripts that introduce `swifttui` one
concept at a time. Each file is a complete program with top-level code: read it in
order, then compile and run the single file you are studying.

## How to run an example

From the repository root, build the library first:

```bash
swift build
```

Then compile and run one script (replace `01_basics` with the step you want):

```bash
swiftc -swift-version 6 -I .build/debug -L .build/debug -lswifttui \
    -Xlinker -rpath -Xlinker .build/debug \
    examples/01_basics.swift -o /tmp/swifttui-example
/tmp/swifttui-example
```

Compile one file at a time: every example is a top-level script, so passing
`examples/*.swift` together would define multiple entry points.

## The steps

### Step 1 — `01_basics.swift`: Geometry, styling, Paragraph
Start with the vocabulary shared by all widgets: `Rect` defines the area a widget
may draw into, `Point`/`Size` describe positions and dimensions, and `Constraint`
resolves available space into concrete sizes. `Style` combines a foreground
`Color`, an optional background, and a `Modifier`; `Paragraph` renders aligned
text with that style. Finally, `StyleRenderer.visibleLength` shows how to measure
a line while ignoring ANSI escape codes.

### Step 2 — `02_layout_and_widgets.swift`: Core widgets and layout
`Block` draws a titled border around any child widget (here a `List` with a
highlighted `selectedIndex`). `Button` pairs a styled label with an `onPress`
closure; calling it shows the callback pattern used for user actions. `Frame`
renders a styled blank screen region, and `verticalLayout` / `gridLayout` measure
rendered widgets to report the space they occupy.

### Step 3 — `03_progress_and_navigation.swift`: Gauge and Tabs (Features 1 & 2)
`Gauge` turns a ratio into a horizontal bar with a custom label or an automatic
percentage; ratios outside `0...1` are clamped. `Tabs` displays selectable titles
separated by a divider, clamping `selectedIndex` and clipping to the rect width.
Both conform to `Widget`, so they can be wrapped in a `Block`.

### Step 4 — `04_table_data.swift`: Table (Feature 4)
`Table` lays out headers and rows in aligned columns. Column widths are derived
from the content and shrunk from the widest column first to fit `rect.width`.
The example also shows `showHeaderSeparator: false`, per-line width checks with
`StyleRenderer.visibleLength`, and embedding a table inside a `Block`.

### Step 5 — `05_charts_and_scrolling.swift`: Sparkline and Scrollbar (Features 5 & 6)
`Sparkline` maps a sequence of `Double` values to block symbols; `maximum` fixes
the scale so multiple charts stay comparable, and `symbols` customizes the bar
characters. `Scrollbar` draws a vertical or horizontal track with a thumb whose
size reflects `viewportLength / contentLength` and whose position reflects
`position` within the scrollable range.

### Step 6 — `06_terminal_input.swift`: TerminalInput, Key, Event (Feature 3)
`TerminalInput.parse` decodes raw ANSI/UTF-8 bytes into `Event` values (including
`.resize` reports), while `parseKeys` returns only `Key` presses. The example
feeds arrow keys into a small selection loop and checks UTF-8 plus incomplete
escape-sequence handling.

### Step 7 — `07_full_dashboard.swift`: Composing a stateful UI
The final example combines the previous steps: `DashboardState` holds the active
tab and scroll offset, `handle(_:)` updates it from `Key` presses produced by
`TerminalInput`, and `DashboardContent` is a custom `Widget` that composes
`Tabs`, `Gauge`, `Sparkline`, and `Table` into one `Rect`. `Block` adds the frame
and `Scrollbar` shows the current scroll position.

### Step 8 — `08_rule_text_padding_clear.swift`: Rule, Text, Padding, Clear
Small composition helpers: `Rule` draws a horizontal divider with an optional
title, `Text` renders inline `TextSpan` runs with per-span styles, `Padding`
insets a child widget with `Insets`, and `Clear` fills an area with spaces.

### Step 9 — `09_barchart_list_tree.swift`: BarChart, ListWidget, Tree
Data-oriented widgets: `BarChart` renders labeled horizontal bars scaled to a
maximum, `ListWidget` shows a windowed/scrollable selection over items, and
`Tree` renders hierarchical `TreeNode` values with expand/collapse markers.

### Step 10 — `10_spinner_canvas.swift`: Spinner and Canvas
`Spinner` renders one frame selected by an index (useful for animations driven by
your own event loop), and `Canvas` is a mutable character buffer with drawing
primitives (`set`, lines, text) that can be rendered as a widget.

## What to notice across the steps

- Every widget implements `func render(in rect: Rect) -> String` and treats the
  rect as a hard boundary (empty rects return `""`).
- Colors and modifiers become ANSI codes through `StyleRenderer`; adjacent cells
  with the same style are merged to keep escape sequences short.
- Indices, ratios, and scroll positions are clamped during rendering instead of
  trapping on invalid input.
- `TerminalInput` produces plain `Key`/`Event` values, leaving application state
  and rendering entirely under your control.

See `readfiles.md` for the file-by-file reference and `Sources/swifttuiDemo/main.swift`
for a single-file overview of the whole library.
