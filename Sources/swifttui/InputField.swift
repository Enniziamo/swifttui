// MARK: - InputField Widget

import Foundation

/// A single-line text input widget with optional cursor and placeholder.
///
/// The cursor is rendered by reversing the character at `cursorIndex` (or a space
/// at the end). This widget is display-only; input handling is managed by the app.
public struct InputField: Widget {
    /// Current input value.
    public let value: String
    /// Placeholder shown when `value` is empty.
    public let placeholder: String
    /// Cursor position as a character index (clamped).
    public let cursorIndex: Int
    /// Whether to show the cursor.
    public let showsCursor: Bool
    /// Style for the input text.
    public let style: Style
    /// Style for placeholder text.
    public let placeholderStyle: Style
    /// Style for the cursor cell.
    public let cursorStyle: Style

    public init(
        value: String = "",
        placeholder: String = "",
        cursorIndex: Int? = nil,
        showsCursor: Bool = true,
        style: Style = Style(),
        placeholderStyle: Style = Style(foreground: .brightBlack),
        cursorStyle: Style = Style(foreground: .black, background: .white)
    ) {
        self.value = value
        self.placeholder = placeholder
        let count = value.count
        let rawIndex = cursorIndex ?? count
        self.cursorIndex = Swift.min(Swift.max(0, rawIndex), count)
        self.showsCursor = showsCursor
        self.style = style
        self.placeholderStyle = placeholderStyle
        self.cursorStyle = cursorStyle
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let line: String
        if value.isEmpty && !showsCursor {
            line = renderPlain(placeholder, width: width, textStyle: placeholderStyle)
        } else if value.isEmpty && showsCursor {
            line = renderWithCursor(chars: [], width: width)
        } else {
            line = renderValue(width: width)
        }

        var result = line + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: .default)
            for _ in 1..<height {
                result += blank + "\n"
            }
        }
        return result
    }

    private func renderValue(width: Int) -> String {
        let chars = Array(value)
        if showsCursor {
            return renderWithCursor(chars: chars, width: width)
        }
        return renderPlain(String(chars.prefix(width)), width: width, textStyle: style)
    }

    private func renderWithCursor(chars: [Character], width: Int) -> String {
        guard width > 0 else { return "" }

        // Ensure cursor is visible within the window by scrolling horizontally.
        let cursor = Swift.min(cursorIndex, chars.count)
        let windowStart: Int
        if cursor >= width {
            windowStart = cursor - width + 1
        } else {
            windowStart = 0
        }
        let windowEnd = Swift.min(chars.count, windowStart + width)
        let visible = Array(chars[windowStart..<windowEnd])
        let cursorInWindow = cursor - windowStart

        var segments: [(text: String, style: Style)] = []
        var column = 0

        for (index, char) in visible.enumerated() {
            if index == cursorInWindow {
                segments.append((String(char), cursorStyle))
            } else {
                segments.append((String(char), style))
            }
            column += 1
            if column >= width { break }
        }

        if cursorInWindow == visible.count && column < width {
            segments.append((" ", cursorStyle))
            column += 1
        }

        if column < width {
            // Show placeholder tail when empty and there is room.
            if chars.isEmpty && !placeholder.isEmpty {
                let remaining = width - column
                let ph = Array(placeholder).prefix(remaining)
                if !ph.isEmpty {
                    segments.append((String(ph), placeholderStyle))
                    column += ph.count
                }
            }
            if column < width {
                segments.append((String(repeating: " ", count: width - column), .default))
            }
        }

        return StyleRenderer.render(segments)
    }

    private func renderPlain(_ text: String, width: Int, textStyle: Style) -> String {
        let chars = Array(text)
        let visible = String(chars.prefix(width))
        let padded = visible + String(repeating: " ", count: Swift.max(0, width - visible.count))
        return StyleRenderer.apply(padded, style: textStyle)
    }
}
