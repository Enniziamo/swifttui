// Step 3: Gauge (Feature 1) and Tabs (Feature 2)
//
// Gauge visualizes a ratio; Tabs shows which section is active.

import swifttui

// 1. Gauge: clamp ratio to 0...1, optionally overlay a label or percentage.
let download = Gauge(
    ratio: 0.65,
    label: "Downloading",
    filledStyle: Style(foreground: .green, modifier: .bold),
    filledChar: "#",
    unfilledChar: "."
)
print("Gauge with label:")
print(download.render(in: Rect(x: 0, y: 0, width: 32, height: 1)), terminator: "")

let autoPercent = Gauge(ratio: 1.4, filledChar: "=", unfilledChar: "-")
print("Gauge with automatic percentage (1.4 clamped to 100%):")
print(autoPercent.render(in: Rect(x: 0, y: 0, width: 20, height: 1)), terminator: "")

// 2. Tabs: selectedIndex is clamped and rendering is clipped to the width.
let tabs = Tabs(
    ["Overview", "Files", "Settings", "Help"],
    selectedIndex: 2,
    divider: " │ "
)
print("Tabs with Settings selected:")
print(tabs.render(in: Rect(x: 0, y: 0, width: 45, height: 1)), terminator: "")

let narrowTabs = Tabs(["Overview", "Files"], selectedIndex: 0, divider: "|")
print("Tabs clipped to 12 columns:")
print(narrowTabs.render(in: Rect(x: 0, y: 0, width: 12, height: 1)), terminator: "")

// 3. Both widgets conform to Widget, so Block can wrap them.
print("Gauge inside a Block:")
print(Block(download, title: "Progress").render(in: Rect(x: 0, y: 0, width: 34, height: 3)), terminator: "")
