// MARK: - Canvas Widget

import Foundation

/// A simple drawable character canvas.
///
/// `Canvas` stores a 2D grid of characters that can be mutated with drawing
/// primitives and then rendered as a widget. Useful for custom plots or ASCII art.
public struct Canvas: Widget {
    public private(set) var width: Int
    public private(set) var height: Int
    public var style: Style
    private var cells: [Character]

    public init(width: Int, height: Int, fill: Character = " ", style: Style = Style()) {
        self.width = Swift.max(0, width)
        self.height = Swift.max(0, height)
        self.style = style
        self.cells = Array(repeating: fill, count: self.width * self.height)
    }

    /// Returns the character at the given coordinates, or `nil` when out of bounds.
    public func get(x: Int, y: Int) -> Character? {
        guard x >= 0, y >= 0, x < width, y < height else { return nil }
        return cells[y * width + x]
    }

    /// Sets a character at the given coordinates. Out-of-bounds writes are ignored.
    public mutating func set(x: Int, y: Int, char: Character) {
        guard x >= 0, y >= 0, x < width, y < height else { return }
        cells[y * width + x] = char
    }

    /// Draws a horizontal line.
    public mutating func drawHorizontalLine(y: Int, x0: Int, x1: Int, char: Character = "-") {
        guard y >= 0, y < height else { return }
        let start = Swift.min(x0, x1)
        let end = Swift.max(x0, x1)
        for x in start...end {
            set(x: x, y: y, char: char)
        }
    }

    /// Draws a vertical line.
    public mutating func drawVerticalLine(x: Int, y0: Int, y1: Int, char: Character = "|") {
        guard x >= 0, x < width else { return }
        let start = Swift.min(y0, y1)
        let end = Swift.max(y0, y1)
        for y in start...end {
            set(x: x, y: y, char: char)
        }
    }

    /// Draws text starting at the given coordinates. Characters outside bounds are clipped.
    public mutating func drawText(x: Int, y: Int, text: String) {
        guard y >= 0, y < height else { return }
        var cursorX = x
        for char in text {
            if cursorX >= width { break }
            if cursorX >= 0 {
                set(x: cursorX, y: y, char: char)
            }
            cursorX += 1
        }
    }

    public func render(in rect: Rect) -> String {
        let outWidth = Swift.max(0, rect.width)
        let outHeight = Swift.max(0, rect.height)
        guard outWidth > 0, outHeight > 0 else { return "" }

        var result = ""
        for row in 0..<outHeight {
            var line = ""
            line.reserveCapacity(outWidth)
            for col in 0..<outWidth {
                if let char = get(x: col, y: row) {
                    line.append(char)
                } else {
                    line.append(" ")
                }
            }
            result += StyleRenderer.apply(line, style: style) + "\n"
        }
        return result
    }
}
