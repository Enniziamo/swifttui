# swifttui

A Swift implementation inspired by Ratatui, bringing declarative terminal UI building blocks to the Swift ecosystem.

swifttui is an open-source Swift package for building terminal user interfaces (TUIs). Inspired by the design and concepts of Ratatui, it aims to bring a similar widget-oriented approach to Swift.

The project explores how Ratatui's core ideas can be expressed through Swift's type system, value-oriented design, and modern language features.

Status: Early development. APIs and functionality are subject to change.
Features
Widget-based architecture — Build terminal interfaces using reusable components.
Layout primitives — Geometry types, constraints, alignment, and layout helpers.
Styling system — Foreground colors, background colors, and text modifiers.
Built-in widgets — Block, Paragraph, Button, List, Gauge (progress bar), Tabs (tab bar), Table (tabular data), Sparkline (compact trend bars), Scrollbar (scroll indicator), Rule, Text, Padding, Clear, BarChart, ListWidget, Tree, Spinner, Canvas, Checkbox, RadioGroup, InputField, StatusBar, Toast, and Badge.
Terminal events — Keyboard and terminal event representations, plus ANSI input parsing with `TerminalInput`.
Modern Swift — Built with Swift 6 language mode and Sendable support in core types.
Getting Started
Requirements
Swift 6.3 or later
A Swift Package Manager-compatible environment
Installation

Add swifttui to your Package.swift dependencies:

swift
dependencies: [
    .package(
        url: "https://github.com/Enniziamo/swifttui.git",
        branch: "main"
    )
]


Then add the library to your target:

swift
.target(
    name: "YourApp",
    dependencies: [
        .product(name: "swifttui", package: "swifttui")
    ]
)

Usage

Import the package:

swift
import swifttui

Creating a Paragraph
swift
let paragraph = Paragraph(
    "Hello, swifttui!",
    style: Style(
        foreground: .cyan,
        modifier: .bold
    ),
    alignment: .center
)

let output = paragraph.render(
    in: Rect(x: 0, y: 0, width: 40, height: 5)
)

print(output)

Styling
swift
let titleStyle = Style(
    foreground: .green,
    background: .black,
    modifier: .bold
)

let warningStyle = Style(
    foreground: .yellow,
    modifier: .underline
)


Available colors include:

Black, Red, Green, Yellow
Blue, Magenta, Cyan, White
Bright variants of all supported colors

Available text modifiers include:

Bold
Dim
Italic
Underline
Blink
Reverse
Concealed
Crossed out
Creating a List
swift
let menu = List(
    ["Home", "Settings", "About", "Exit"],
    selectedIndex: 1
)

let output = menu.render(
    in: Rect(x: 0, y: 0, width: 40, height: 10)
)

print(output)

Using Widgets
swift
let content = Paragraph(
    "Welcome to swifttui",
    style: .green,
    alignment: .center
)

let block = Block(
    content,
    title: "Dashboard"
)

print(
    block.render(
        in: Rect(x: 0, y: 0, width: 40, height: 10)
    )
)

Gauge, Tabs, Table, Sparkline, Scrollbar, Rule, Text, Padding, Clear, BarChart, ListWidget, Tree, Spinner, Canvas, Checkbox, RadioGroup, InputField, StatusBar, Toast, Badge, and TerminalInput
swift
let gauge = Gauge(ratio: 0.65, label: "Downloading")
print(gauge.render(in: Rect(x: 0, y: 0, width: 30, height: 1)))

let tabs = Tabs(["Home", "Library", "Settings"], selectedIndex: 1)
print(tabs.render(in: Rect(x: 0, y: 0, width: 35, height: 1)))

let table = Table(
    headers: ["Name", "Role"],
    rows: [
        ["Alice", "Admin"],
        ["Bob", "User"]
    ]
)
print(table.render(in: Rect(x: 0, y: 0, width: 24, height: 5)))

let sparkline = Sparkline([0, 2, 5, 3, 8, 6, 10])
print(sparkline.render(in: Rect(x: 0, y: 0, width: 20, height: 1)))

let scrollbar = Scrollbar(position: 15, contentLength: 100, viewportLength: 25)
print(scrollbar.render(in: Rect(x: 0, y: 0, width: 1, height: 8)))

let rule = Rule(title: "Section", alignment: .center)
print(rule.render(in: Rect(x: 0, y: 0, width: 24, height: 1)))

let text = Text([
    TextSpan("Status: ", style: Style(foreground: .white)),
    TextSpan("OK", style: Style(foreground: .green, modifier: .bold))
])
print(text.render(in: Rect(x: 0, y: 0, width: 20, height: 1)))

let padded = Padding(Insets(horizontal: 2, vertical: 0), child: Paragraph("Inset"))
print(padded.render(in: Rect(x: 0, y: 0, width: 20, height: 1)))

let clear = Clear()
print(clear.render(in: Rect(x: 0, y: 0, width: 10, height: 1)))

let chart = BarChart([BarChartItem("API", value: 12), BarChartItem("DB", value: 7)], maximum: 12)
print(chart.render(in: Rect(x: 0, y: 0, width: 22, height: 2)))

let scrollableList = ListWidget(items: ["Inbox", "Archive", "Trash"], selectedIndex: 1, offset: 0)
print(scrollableList.render(in: Rect(x: 0, y: 0, width: 14, height: 2)))

let tree = Tree([TreeNode("src", children: [TreeNode("main.swift"), TreeNode("lib.swift")])])
print(tree.render(in: Rect(x: 0, y: 0, width: 20, height: 3)))

let spinner = Spinner(frameIndex: 1, label: "Loading")
print(spinner.render(in: Rect(x: 0, y: 0, width: 16, height: 1)))

var canvas = Canvas(width: 8, height: 2)
canvas.drawText(x: 1, y: 1, text: "Hello")
print(canvas.render(in: Rect(x: 0, y: 0, width: 8, height: 2)))

let checkbox = Checkbox("Remember me", isChecked: true)
print(checkbox.render(in: Rect(x: 0, y: 0, width: 20, height: 1)))

let radio = RadioGroup(["Small", "Medium", "Large"], selectedIndex: 1)
print(radio.render(in: Rect(x: 0, y: 0, width: 14, height: 3)))

let input = InputField(value: "hello", placeholder: "Name", cursorIndex: 5)
print(input.render(in: Rect(x: 0, y: 0, width: 20, height: 1)))

let status = StatusBar(left: "Ready", center: "swifttui", right: "Ln 1")
print(status.render(in: Rect(x: 0, y: 0, width: 40, height: 1)))

let toast = Toast("Saved successfully", level: .success)
print(toast.render(in: Rect(x: 0, y: 0, width: 30, height: 1)))

let badge = Badge("NEW", style: Style(foreground: .black, background: .green))
print(badge.render(in: Rect(x: 0, y: 0, width: 8, height: 1)))

// Decode raw terminal input (including ANSI escape sequences)
let events = TerminalInput.parse("\u{001B}[A\r")
print(events) // [key(.up), key(.enter)]

See the `examples/` folder for ten step-by-step Swift scripts, and readfiles.md for a file-by-file explanation of the project.

Architecture

The library is organized around a small set of core abstractions:

Component	Purpose
Widget	Protocol for renderable UI components
Rect	Terminal screen regions
Point / Size	Geometry primitives
Constraint	Layout dimension constraints
Style / Color	Visual styling
Block	Bordered container widget
Paragraph	Text rendering
Button	Button widget
List	List rendering
Gauge	Progress bar widget with label or percentage overlay
Tabs	Selectable horizontal tab bar
Table	Aligned tabular data with optional headers
Sparkline	Compact bar-graph for numeric trends
Scrollbar / ScrollbarOrientation	Scroll position indicator (vertical or horizontal)
StyleRenderer	Shared ANSI escape-code rendering helper
Frame	Screen frame representation
Key / Event	Terminal event types
TerminalInput	Parser for raw terminal bytes and ANSI escape sequences
Development

Clone the repository:

bash
git clone https://github.com/Enniziamo/swifttui.git
cd swifttui


Build the package:

bash
swift build


Run tests:

bash
swift test


Run the demo executable:

bash
swift run swifttui-demo

Roadmap

The project is actively evolving. Potential areas of development include:

More built-in widgets
Advanced layout composition
Improved terminal rendering
Interactive terminal event handling
Terminal backend and screen management
Richer styling capabilities
More examples and documentation
API refinements and test coverage
Inspiration

swifttui is inspired by Ratatui, an established terminal UI library written in Rust.

This project explores bringing similar concepts and developer ergonomics to Swift.

Contributing

Contributions, suggestions, bug reports, and ideas are welcome.

Feel free to open an issue or submit a pull request.

License

See the repository's license file for licensing information.
