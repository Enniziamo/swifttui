// MARK: - Shared ANSI Style Rendering

import Foundation

/// Converts `Style` values into ANSI escape sequences for terminal output.
///
/// New widgets use this helper so that styling rules stay consistent across the library.
public enum StyleRenderer {
    /// The ANSI escape sequence that enables the given style (without a trailing reset).
    public static func prefix(for style: Style) -> String {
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

        return ansi
    }

    /// Wraps `text` with the ANSI codes for `style` followed by a reset sequence.
    public static func apply(_ text: String, style: Style) -> String {
        prefix(for: style) + text + "\u{001B}[0m"
    }

    /// Renders a sequence of styled text runs, merging adjacent runs that share a style.
    public static func render(_ segments: [(text: String, style: Style)]) -> String {
        var result = ""
        var pendingText = ""
        var pendingStyle: Style?

        for segment in segments {
            guard !segment.text.isEmpty else { continue }

            if let current = pendingStyle, current == segment.style {
                pendingText += segment.text
            } else {
                if let current = pendingStyle {
                    result += apply(pendingText, style: current)
                }
                pendingStyle = segment.style
                pendingText = segment.text
            }
        }

        if let current = pendingStyle {
            result += apply(pendingText, style: current)
        }

        return result
    }

    /// The number of printable characters in `text`, ignoring ANSI CSI escape sequences.
    public static func visibleLength(of text: String) -> Int {
        let scalars = Array(text.unicodeScalars)
        var count = 0
        var index = 0

        while index < scalars.count {
            if scalars[index].value == 0x1B, index + 1 < scalars.count, scalars[index + 1].value == 0x5B {
                // Skip CSI sequence: ESC [ parameters/intermediates final-byte
                index += 2
                while index < scalars.count && !(0x40...0x7E).contains(scalars[index].value) {
                    index += 1
                }
                if index < scalars.count { index += 1 }
            } else {
                count += 1
                index += 1
            }
        }

        return count
    }
}
