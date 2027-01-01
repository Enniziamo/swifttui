// A simple demonstration of swifttui - a Swift port of ratatui
import swifttui

print("swifttui Demo - Terminal User Interface Library")
print("==============================================")

// Demonstrate Rect
let rect = Rect(x: 0, y: 0, width: 40, height: 10)
print("Rect: \(rect.x), \(rect.y), \(rect.width)x\(rect.height)")

// Demonstrate Point and Size
let point = Point(x: 5, y: 5)
let size = Size(width: 30, height: 10)
print("Point: \(point.x), \(point.y)")
print("Size: \(size.width)x\(size.height)")

// Demonstrate Color and Style
let redStyle = Style(foreground: .red, modifier: .bold)
let blueBgStyle = Style(background: .blue)
print("Red bold style ANSI prefix: \(redStyle.modifier.ansiPrefix)")
print("Blue background ANSI code: \(blueBgStyle.background!.ansiCode)")

// Demonstrate Paragraph with explicit style
let paragraphStyle = Style(foreground: .cyan, modifier: .bold)
let paragraph = Paragraph("Hello, swifttui!", style: paragraphStyle, alignment: .center)
let paraRect = Rect(x: 0, y: 0, width: 30, height: 5)
let rendered = paragraph.render(in: paraRect)
print("Paragraph rendered (first 50 chars): \(rendered.prefix(50))")

// Demonstrate Style convenience types
let primaryBg = Style(background: .black)
let primaryText = Style(foreground: .white, modifier: .bold)
print("Primary background style: \(primaryBg)")
print("Primary text style: \(primaryText)")

// Demonstrate Modifier
print("Bold modifier ansiPrefix: \(Modifier.bold.ansiPrefix)")
print("Reset modifier ansiPrefix: \(Modifier.none.ansiPrefix)")

// Demonstrate Constraint
let fixedConstraint = Constraint.pixels(10)
let percentConstraint = Constraint.percentage(50)
print("Pixels constraint (available: 20): \(fixedConstraint.resolve(in: 20))")
print("Percentage constraint (available: 100): \(percentConstraint.resolve(in: 100))")

// Demonstrate Alignment
let centerAlign = Alignment.center
print("Center offset in 20 with total 10: \(centerAlign.offset(in: 20, total: 10))")

// Demonstrate List
let items = ["Option 1", "Option 2", "Option 3", "Option 4"]
let list = List(items, selectedIndex: 2)
let listRect = Rect(x: 0, y: 0, width: 20, height: 6)
let listRendered = list.render(in: listRect)
print("List rendered (first 60 chars): \(listRendered.prefix(60))")

// Demonstrate Key enum
let enterKey: Key = .enter
print("Enter key: \(enterKey)")

// Demonstrate Event enum
let resizeEvent: Event = .resize(80, 24)
let keyEvent: Event = .key(.up)
print("Resize event: \(resizeEvent)")
print("Key event: \(keyEvent)")

// Feature 1: Gauge (progress bar)
let gauge = Gauge(ratio: 0.65, label: "Downloading", filledStyle: Style(foreground: .green, modifier: .bold))
let gaugeRect = Rect(x: 0, y: 0, width: 30, height: 1)
print("\nGauge rendered:")
print(gauge.render(in: gaugeRect), terminator: "")

// Feature 2: Tabs (tab bar)
let tabs = Tabs(["Home", "Library", "Settings"], selectedIndex: 1)
let tabsRect = Rect(x: 0, y: 0, width: 35, height: 1)
print("Tabs rendered:")
print(tabs.render(in: tabsRect), terminator: "")

// Feature 3: TerminalInput (ANSI key/event parser)
let rawInput = "\u{001B}[A\u{001B}[3~a\u{001B}[8;100;40t"
let events = TerminalInput.parse(rawInput)
print("Parsed \(events.count) events from raw terminal input:")
for event in events {
    print("  \(event)")
}

// Feature 4: Table (tabular data)
let table = Table(
    headers: ["Name", "Role"],
    rows: [
        ["Alice", "Admin"],
        ["Bob", "User"]
    ]
)
let tableRect = Rect(x: 0, y: 0, width: 24, height: 5)
print("\nTable rendered:")
print(table.render(in: tableRect), terminator: "")

// Feature 5: Sparkline (compact trend bars)
let sparkline = Sparkline([0, 2, 5, 3, 8, 6, 10, 4, 7], style: Style(foreground: .magenta))
let sparklineRect = Rect(x: 0, y: 0, width: 20, height: 1)
print("\nSparkline rendered:")
print(sparkline.render(in: sparklineRect), terminator: "")

// Feature 6: Scrollbar (scroll position indicator)
let scrollbar = Scrollbar(
    orientation: .vertical,
    position: 15,
    contentLength: 100,
    viewportLength: 25
)
let scrollbarRect = Rect(x: 0, y: 0, width: 1, height: 8)
print("Scrollbar rendered:")
print(scrollbar.render(in: scrollbarRect), terminator: "")

// Feature 7: Rule (divider)
let rule = Rule(title: "Section", alignment: .center, style: Style(foreground: .brightBlack))
print("\nRule rendered:")
print(rule.render(in: Rect(x: 0, y: 0, width: 30, height: 1)), terminator: "")

// Feature 8: Text (styled spans)
let text = Text([
    TextSpan("Status: ", style: Style(foreground: .white)),
    TextSpan("OK", style: Style(foreground: .green, modifier: .bold))
])
print("Text rendered:")
print(text.render(in: Rect(x: 0, y: 0, width: 20, height: 1)), terminator: "")

// Feature 9: Padding (layout inset)
let padded = Padding(Insets(horizontal: 2, vertical: 0), child: Paragraph("Inset", style: Style(foreground: .yellow)))
print("Padding rendered:")
print(padded.render(in: Rect(x: 0, y: 0, width: 20, height: 1)), terminator: "")

// Feature 10: Clear (erase area)
let clear = Clear(style: Style(background: .blue))
print("Clear rendered (blue background line):")
print(clear.render(in: Rect(x: 0, y: 0, width: 10, height: 1)), terminator: "")

// Feature 11: BarChart
let chart = BarChart([
    BarChartItem("Swift", value: 9),
    BarChartItem("Go", value: 6),
    BarChartItem("Rust", value: 7)
], maximum: 10)
print("\nBarChart rendered:")
print(chart.render(in: Rect(x: 0, y: 0, width: 24, height: 3)), terminator: "")

// Feature 12: ListWidget (scrolling)
let listWidget = ListWidget(items: ["One", "Two", "Three", "Four"], selectedIndex: 2, offset: 1)
print("ListWidget rendered:")
print(listWidget.render(in: Rect(x: 0, y: 0, width: 12, height: 3)), terminator: "")

// Feature 13: Tree
let tree = Tree([
    TreeNode("src", children: [TreeNode("main.swift"), TreeNode("lib.swift")], expanded: true),
    TreeNode("Tests", children: [TreeNode("demo.swift")], expanded: false)
])
print("Tree rendered:")
print(tree.render(in: Rect(x: 0, y: 0, width: 20, height: 4)), terminator: "")

// Feature 14: Spinner
let spinner = Spinner(frameIndex: 1, label: "Loading")
print("Spinner rendered:")
print(spinner.render(in: Rect(x: 0, y: 0, width: 16, height: 1)), terminator: "")

// Feature 15: Canvas
var canvas = Canvas(width: 10, height: 3)
canvas.drawHorizontalLine(y: 0, x0: 0, x1: 9, char: "-")
canvas.drawText(x: 1, y: 1, text: "Canvas")
canvas.drawVerticalLine(x: 0, y0: 0, y1: 2, char: "|")
print("Canvas rendered:")
print(canvas.render(in: Rect(x: 0, y: 0, width: 10, height: 3)), terminator: "")

print("\nswifttui Demo Complete!")
print("This is a terminal UI library inspired by ratatui, written in Swift.")
