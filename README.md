# swifttui

A Swift implementation inspired by Ratatui, bringing declarative terminal UI building blocks to the Swift ecosystem.

swifttui is an open-source Swift package for building terminal user interfaces (TUIs). Inspired by the design and concepts of Ratatui, it aims to bring a similar widget-oriented approach to Swift.

The project explores how Ratatui's core ideas can be expressed through Swift's type system, value-oriented design, and modern language features.

Status: Early development. APIs and functionality are subject to change.
Features
Widget-based architecture — Build terminal interfaces using reusable components.
Layout primitives — Geometry types, constraints, alignment, and layout helpers.
Styling system — Foreground colors, background colors, and text modifiers.
Built-in widgets — Block, Paragraph, Button, and List.
Terminal events — Basic keyboard and terminal event representations.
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
Frame	Screen frame representation
Key / Event	Terminal event types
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
