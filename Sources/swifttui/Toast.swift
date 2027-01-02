// MARK: - Toast Widget

import Foundation

/// A small notification banner with a level, message, and styling.
///
/// Useful for transient status messages (info/success/warning/error).
public struct Toast: Widget {
    public enum Level: Sendable, Equatable {
        case info
        case success
        case warning
        case error

        public var label: String {
            switch self {
            case .info: return "INFO"
            case .success: return "OK"
            case .warning: return "WARN"
            case .error: return "ERR"
            }
        }

        public var defaultStyle: Style {
            switch self {
            case .info: return Style(foreground: .cyan, modifier: .bold)
            case .success: return Style(foreground: .green, modifier: .bold)
            case .warning: return Style(foreground: .yellow, modifier: .bold)
            case .error: return Style(foreground: .red, modifier: .bold)
            }
        }
    }

    /// Toast severity level.
    public let level: Level
    /// Message text.
    public let message: String
    /// Style used for the level badge.
    public let levelStyle: Style
    /// Style used for the message.
    public let messageStyle: Style

    public init(
        _ message: String,
        level: Level = .info,
        levelStyle: Style? = nil,
        messageStyle: Style = Style()
    ) {
        self.message = message
        self.level = level
        self.levelStyle = levelStyle ?? level.defaultStyle
        self.messageStyle = messageStyle
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let badge = "[\(level.label)]"
        let prefix = badge + " "
        var segments: [(text: String, style: Style)] = []

        if prefix.count <= width {
            segments.append((prefix, levelStyle))
            let remaining = width - prefix.count
            let msg = String(Array(message).prefix(remaining))
            if !msg.isEmpty {
                segments.append((msg, messageStyle))
            }
            let used = prefix.count + msg.count
            if used < width {
                segments.append((String(repeating: " ", count: width - used), .default))
            }
        } else {
            // If the badge doesn't fit, show a clipped badge.
            let clipped = String(Array(badge).prefix(width))
            segments.append((clipped, levelStyle))
        }

        var result = StyleRenderer.render(segments) + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: .default)
            for _ in 1..<height {
                result += blank + "\n"
            }
        }
        return result
    }
}
