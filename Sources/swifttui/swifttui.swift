// MARK: - swifttui: A Swift port of ratatui TUI framework
// Inspired by ratatui (https://github.com/ratatui/ratatui)
// A terminal user interface library for Swift

import Foundation

// MARK: - Core Geometry Types

/// A point in 2D space
public struct Point: Equatable, Sendable {
    public var x: Int
    public var y: Int

    public init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }
}

/// A size in 2D space
public struct Size: Equatable, Sendable {
    public var width: Int
    public var height: Int

    public init(width: Int, height: Int) {
        self.width = width
        self.height = height
    }
}

/// A rectangle region of the terminal screen
public struct Rect: Equatable, Sendable {
    public var x: Int
    public var y: Int
    public var width: Int
    public var height: Int

    public init(x: Int, y: Int, width: Int, height: Int) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }

    public init(point: Point, size: Size) {
        self.x = point.x
        self.y = point.y
        self.width = size.width
        self.height = size.height
    }

    /// Empty rect at origin
    public static var zero: Rect {
        Rect(x: 0, y: 0, width: 0, height: 0)
    }

    /// Check if rect is empty
    public var isEmpty: Bool {
        width == 0 || height == 0
    }

    /// Get the point (origin) of the rect
    public var point: Point {
        Point(x: x, y: y)
    }

    /// Get the size of the rect
    public var size: Size {
        Size(width: width, height: height)
    }

    /// Union of two rects
    public func union(_ other: Rect) -> Rect {
        let minX = Swift.min(self.x, other.x)
        let minY = Swift.min(self.y, other.y)
        let maxX = Swift.max(self.x + self.width, other.x + other.width)
        let maxY = Swift.max(self.y + self.height, other.y + other.height)
        return Rect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    /// Check if point is inside rect
    public func contains(_ point: Point) -> Bool {
        point.x >= x && point.x < x + width && point.y >= y && point.y < y + height
    }
}

// MARK: - Layout Constraints

/// A constraint on a dimension
public enum Constraint: Equatable, Sendable {
    case percentage(Double)
    /// Fixed size in pixels/columns
    case pixels(Int)
    /// Minimal size
    case min(Int)
    /// Maximum size
    case max(Int)
    /// Any (unconstrained)
    case unbounded

    public func resolve(in available: Int) -> Int {
        switch self {
        case .percentage(let p):
            let value = Int(Double(available) * p / 100.0)
            return Swift.max(0, value)
        case .pixels(let p):
            return Swift.max(0, Swift.min(p, available))
        case .min(let p):
            return Swift.max(0, p)
        case .max(let p):
            return Swift.min(p, available)
        case .unbounded:
            return available
        }
    }
}

/// Direction of layout
public enum Direction: Int, Equatable, Sendable, CaseIterable {
    case vertical
    case horizontal
}

/// Alignment along an axis
public enum Alignment: Equatable, Sendable {
    case start
    case center
    case end

    public func offset(in size: Int, total: Int) -> Int {
        switch self {
        case .start: return 0
        case .center: return (size - total) / 2
        case .end: return size - total
        }
    }
}

// MARK: - Styling

/// Terminal text modifiers
public enum Modifier: Equatable, Sendable, Hashable {
    case none
    case bold
    case dim
    case italic
    case underline
    case blink
    case reverse
    case concealed
    case crossedOut

    public var ansiPrefix: Int {
        switch self {
        case .none: return 0
        case .bold: return 1
        case .dim: return 2
        case .italic: return 3
        case .underline: return 4
        case .blink: return 5
        case .reverse: return 7
        case .concealed: return 8
        case .crossedOut: return 9
        }
    }

    public var description: String {
        switch self {
        case .none: return ""
        case .bold: return "bold"
        case .dim: return "dim"
        case .italic: return "italic"
        case .underline: return "underline"
        case .blink: return "blink"
        case .reverse: return "reverse"
        case .concealed: return "concealed"
        case .crossedOut: return "crossed_out"
        }
    }
}

/// A style for styling widgets
public struct Style: Equatable, Sendable, Hashable {
    /// Foreground color (text color)
    public var foreground: Color?
    /// Background color
    public var background: Color?
    /// Text modifiers
    public var modifier: Modifier

    public init(
        foreground: Color? = nil,
        background: Color? = nil,
        modifier: Modifier = .none
    ) {
        self.foreground = foreground
        self.background = background
        self.modifier = modifier
    }

    /// Default (unstyled) style
    public static var `default`: Style {
        Style()
    }

    /// Black foreground
    public static var black: Style {
        Style(foreground: .black)
    }

    /// Red foreground
    public static var red: Style {
        Style(foreground: .red)
    }

    /// Green foreground
    public static var green: Style {
        Style(foreground: .green)
    }

    /// Yellow foreground
    public static var yellow: Style {
        Style(foreground: .yellow)
    }

    /// Blue foreground
    public static var blue: Style {
        Style(foreground: .blue)
    }

    /// Magenta foreground
    public static var magenta: Style {
        Style(foreground: .magenta)
    }

    /// Cyan foreground
    public static var cyan: Style {
        Style(foreground: .cyan)
    }

    /// White foreground
    public static var white: Style {
        Style(foreground: .white)
    }

    /// Reset/styleless
    public static var reset: Style {
        Style()
    }
}

/// Terminal colors
public enum Color: Equatable, Sendable, Hashable {
    case black
    case red
    case green
    case yellow
    case blue
    case magenta
    case cyan
    case white
    case brightBlack
    case brightRed
    case brightGreen
    case brightYellow
    case brightBlue
    case brightMagenta
    case brightCyan
    case brightWhite

    /// ANSI color code (1-8 for foreground, 10-17 for background with offset)
    public var ansiCode: Int {
        switch self {
        case .black: return 0
        case .red: return 1
        case .green: return 2
        case .yellow: return 3
        case .blue: return 4
        case .magenta: return 5
        case .cyan: return 6
        case .white: return 7
        case .brightBlack: return 8
        case .brightRed: return 9
        case .brightGreen: return 10
        case .brightYellow: return 11
        case .brightBlue: return 12
        case .brightMagenta: return 13
        case .brightCyan: return 14
        case .brightWhite: return 15
        }
    }
}

// MARK: - Widget Protocol

/// A renderable widget for the TUI
public protocol Widget: Sendable {
    /// Render the widget within the given rectangle, returning styled text
    /// - Parameter rect: The rendering rectangle
    /// - Returns: A string representation of the widget (may include ANSI escape codes)
    func render(in rect: Rect) -> String
}

/// Type-erased widget
public struct AnyWidget: Sendable {
    let _render: @Sendable (Rect) -> String
    public init<W: Widget>(_ widget: W) {
        self._render = widget.render(in:)
    }
    public func render(in rect: Rect) -> String {
        _render(rect)
    }
}

// MARK: - Common Widgets

/// A block widget with optional title and border style
public struct Block: Widget {
    let title: String?
    let titleAlignment: Alignment
    let borderStyle: Style
    let style: Style
    let child: AnyWidget?

    public init(
        _ child: some Widget,
        title: String? = nil,
        titleAlignment: Alignment = .center,
        borderStyle: Style = Style(),
        style: Style = Style()
    ) {
        self.child = AnyWidget(Paragraph(""))
        self.title = title
        self.titleAlignment = titleAlignment
        self.borderStyle = borderStyle
        self.style = style
    }

    public func render(in rect: Rect) -> String {
        let effectiveWidth = rect.width
        let effectiveHeight = rect.height
        let childContent = child?.render(in: rect) ?? ""

        // Draw top border
        var result = "+" + String(repeating: "-", count: Swift.max(0, effectiveWidth - 2)) + "+\n"

        // Draw title if present
        if let title = title, !title.isEmpty {
            let titleLine = "|" + title + String(repeating: " ", count: Swift.max(0, effectiveWidth - 2 - title.count)) + "|"
            result += titleLine + "\n"
        } else {
            result += "|" + String(repeating: " ", count: effectiveWidth - 2) + "|\n"
        }

        // Draw child in the middle
        let childLines = childContent.components(separatedBy: "\n")
        let visibleChildLines = min(childLines.count, Swift.max(0, effectiveHeight - 2))
        for i in 0..<visibleChildLines {
            let line = childLines[Swift.max(0, i)]
            let padding = effectiveWidth - 2 - line.count
            result += "|" + line + String(repeating: " ", count: Swift.max(0, padding)) + "|"
            if i < visibleChildLines - 1 {
                result += "\n"
            }
        }
        // Fill remaining space with empty lines
        for _ in visibleChildLines..<Swift.max(0, effectiveHeight - 2) {
            result += "|" + String(repeating: " ", count: effectiveWidth - 2) + "|\n"
        }

        // Draw bottom border
        result += "+" + String(repeating: "-", count: Swift.max(0, effectiveWidth - 2)) + "+\n"

        return result
    }
}

/// A paragraph widget for displaying text
public struct Paragraph: Widget {
    let text: String
    let style: Style
    let alignment: Alignment

    public init(
        _ text: String,
        style: Style = Style(),
        alignment: Alignment = .start
    ) {
        self.text = text
        self.style = style
        self.alignment = alignment
    }

    public func render(in rect: Rect) -> String {
        let lines = text.components(separatedBy: "\n")
        let visibleLines = min(lines.count, rect.height)
        let clampedLines = lines.prefix(visibleLines)

    // Store effectiveWidth for later use
    let effectiveWidth = rect.width
    var result = ""
    for line in clampedLines {
        var styledLine: String

        switch alignment {
        case .start:
            styledLine = line
        case .center:
            let padding = Swift.max(0, effectiveWidth - line.count)
            let leftPad = padding / 2
            styledLine = String(repeating: " ", count: leftPad) + line + String(repeating: " ", count: padding - leftPad)
        case .end:
            let padding = Swift.max(0, effectiveWidth - line.count)
            styledLine = String(repeating: " ", count: padding) + line
        }

        // Apply style ANSI codes
        let styled = applyStyle(styledLine, style: style)
        result += styled + "\n"
    }

    // If we have fewer lines than rect height, pad with empty lines
    let emptyLinesNeeded = Swift.max(0, rect.height - clampedLines.count)
    for _ in 0..<emptyLinesNeeded {
        result += applyStyle(String(repeating: " ", count: Swift.max(0, effectiveWidth)), style: style) + "\n"
    }

    return result
    }

    /// Apply ANSI style codes to a string
    private func applyStyle(_ string: String, style: Style) -> String {
        var ansi = ""

        if style.modifier != .none {
            ansi += "\u{001B}[\(style.modifier.ansiPrefix)m"
        }

        if let fg = style.foreground {
            ansi += "\u{001B}[3\(fg.ansiCode)m"
        }

        if let bg = style.background {
            ansi += "\u{001B}[4\(bg.ansiCode)m"
        }

        let reset = "\u{001B}[0m"
        return ansi + string + reset
    }
}

/// A button widget
public struct Button: Widget {
    let title: String
    let style: Style
    let onPress: @Sendable () -> Void

    public init(
        _ title: String,
        style: Style = Style(),
        onPress: @escaping @Sendable () -> Void = {}
    ) {
        self.title = title
        self.style = style
        self.onPress = onPress
    }

    public func render(in rect: Rect) -> String {
        let lines = title.components(separatedBy: "\n")
        let visibleLines = min(lines.count, rect.height)
        let clampedLines = lines.prefix(visibleLines)

        var result = ""
        for line in clampedLines {
            let effectiveWidth = rect.width
            let styledLine = applyStyle(line, style: style)
            result += styledLine + "\n"
        }

        // If no lines rendered, show default button text
        if result.isEmpty {
            let styledBtn = applyStyle("Press", style: style)
            result = styledBtn + "\n"
        }

        return result
    }

    private func applyStyle(_ string: String, style: Style) -> String {
        var ansi = ""

        if style.modifier != .none {
            ansi += "\u{001B}[\(style.modifier.ansiPrefix)m"
        }

        if let fg = style.foreground {
            ansi += "\u{001B}[3\(fg.ansiCode)m"
        }

        if let bg = style.background {
            ansi += "\u{001B}[4\(bg.ansiCode)m"
        }

        let reset = "\u{001B}[0m"
        return ansi + string + reset
    }
}

/// A list widget
public struct List: Widget {
    let items: [String]
    let style: Style
    let selectedStyle: Style
    let selectedIndex: Int
    let shouldWrap: Bool

    public init(
        _ items: [String],
        style: Style = Style(),
        selectedStyle: Style = Style(foreground: .blue, modifier: .bold),
        selectedIndex: Int = 0,
        shouldWrap: Bool = true
    ) {
        self.items = items
        self.style = style
        self.selectedStyle = selectedStyle
        self.selectedIndex = Swift.max(0, Swift.min(selectedIndex, Swift.max(0, items.count - 1)))
        self.shouldWrap = shouldWrap
    }

    public func render(in rect: Rect) -> String {
        let effectiveHeight = rect.height
        let itemCount = min(items.count, effectiveHeight)
        let selectedIdx = selectedIndex % max(1, items.count)

        var result = ""

        for i in 0..<itemCount {
            let item = items[i]
            let isSelected = i == selectedIdx
            let lineStyle = isSelected ? selectedStyle : style
            let prefix = isSelected ? "▸ " : "  "
            let styledItem = applyStyle(prefix + item, style: lineStyle)
            result += styledItem + "\n"
        }

        // Fill remaining space
        let emptyLines = Swift.max(0, effectiveHeight - itemCount)
        for _ in 0..<emptyLines {
            result += applyStyle(String(repeating: " ", count: rect.width), style: style) + "\n"
        }

        return result
    }

    private func applyStyle(_ string: String, style: Style) -> String {
        var ansi = ""

        if style.modifier != .none {
            ansi += "\u{001B}[\(style.modifier.ansiPrefix)m"
        }

        if let fg = style.foreground {
            ansi += "\u{001B}[3\(fg.ansiCode)m"
        }

        if let bg = style.background {
            ansi += "\u{001B}[4\(bg.ansiCode)m"
        }

        let reset = "\u{001B}[0m"
        return ansi + string + reset
    }
}

// MARK: - Layout Engine

/// Layout a list of widgets vertically, returning the total rect used
public func verticalLayout(
    _ items: [any Widget],
    spacing: Int = 1,
    inset: Rect = Rect.zero
) -> Rect {
    var y = inset.y
    var maxHeight = 0

    for item in items {
        let itemRect = item.render(in: Rect(x: inset.x, y: y, width: inset.width, height: 1))
        let lines = itemRect.components(separatedBy: "\n")
        let itemHeight = lines.count
        y += itemHeight + spacing
        maxHeight = Swift.max(maxHeight, itemHeight)
    }

    return Rect(x: inset.x, y: inset.y, width: inset.width, height: Swift.max(0, y - inset.y - spacing))
}

/// Layout a list of widgets in a grid, returning the total rect used
public func gridLayout(
    _ items: [any Widget],
    columns: Int,
    spacing: Int = 1,
    inset: Rect = Rect.zero
) -> Rect {
    guard !items.isEmpty else { return Rect.zero }

    var x = 0
    var y = 0
    var maxItemHeight = 0

    for item in items {
        let itemRect = item.render(in: Rect(x: inset.x + x, y: inset.y + y, width: Swift.max(1, inset.width / columns - spacing), height: inset.height))
        let lines = itemRect.components(separatedBy: "\n")
        let itemHeight = lines.count
        maxItemHeight = Swift.max(maxItemHeight, itemHeight)

        x += Swift.max(1, inset.width / columns + spacing)
        if x >= inset.width {
            x = 0
            y += Swift.max(1, (inset.height / Swift.max(1, (items.count / columns) + 1)))
        }
    }

    let finalY = y + maxItemHeight
    return Rect(x: inset.x, y: inset.y, width: inset.width, height: Swift.max(1, finalY - inset.y))
}

// MARK: - Frame

/// A frame represents a screen area for rendering
public struct Frame {
    let rect: Rect
    let style: Style

    public init(rect: Rect, style: Style = Style()) {
        self.rect = rect
        self.style = style
    }

    /// Render the frame background
    public func renderBackground() -> String {
        // Apply background style using ANSI
        var ansi = ""

        if style.modifier != .none {
            ansi += "\u{001B}[\(style.modifier.ansiPrefix)m"
        }
        if let bg = style.background {
            ansi += "\u{001B}[4\(bg.ansiCode)m"
        }

        let reset = "\u{001B}[0m"
        let lines = (0..<rect.height).map { _ in
            String(repeating: " ", count: rect.width)
        }.joined(separator: "\n")

        return ansi + lines + reset
    }
}

// MARK: - Input Handling (basic)

/// A key press from the terminal
public enum Key: Equatable, Sendable {
    case up
    case down
    case left
    case right
    case enter
    case esc
    case char(Character)
    case backspace
    case delete
    case tab
    case unknown(Int) // raw key code

    public var character: Character? {
        if case .char(let c) = self { return c }
        return nil
    }
}

/// Terminal event
public enum Event: Equatable, Sendable {
    case key(Key)
    case resize(Int, Int) // width, height
    case unknown
}

// MARK: - Default Color Extensions

public extension Color {
    static let systemBackground: Color = .black
    static let systemForeground: Color = .white
}

// MARK: - Style Convenience Extensions

public extension Style {
    static func primaryBackground(_ color: Color = .black) -> Style {
        Style(background: color)
    }

    static func primaryText(_ color: Color = .white, modifier: Modifier = .bold) -> Style {
        Style(foreground: color, modifier: modifier)
    }
}

// MARK: - Widget Extensions

public extension Widget {
    /// Render this widget within a rect, applying the widget's style
    func styledRender(in rect: Rect) -> String {
        render(in: rect)
    }
}

// MARK: - Preview/Example Functions

/// A bordered paragraph
public func borderedParagraph(_ text: String, style: Style = Style()) -> some Widget {
    Block(Paragraph(text, style: style))
}

/// A centered text widget within a rect
public func centeredText(_ text: String, style: Style = Style(), in rect: Rect) -> String {
    let paragraph = Paragraph(text, style: style, alignment: .center)
    return paragraph.render(in: rect)
}

// MARK: - Package Public API Exports

// The types above are the public API of the swifttui package.
// Users can import swifttui and use: Rect, Size, Point, Style, Color, Modifier,
// Widget, Block, Paragraph, Button, List, verticalLayout, gridLayout, Frame, Key, Event.
