// MARK: - Badge Widget

import Foundation

/// A compact inline badge/label widget.
///
/// Renders text like `[ NEW ]` or any custom wrapped label. Useful for tags and
/// status chips inside composed layouts.
public struct Badge: Widget {
    /// The badge text.
    public let text: String
    /// Style applied to the badge.
    public let style: Style
    /// Left wrapper.
    public let prefix: String
    /// Right wrapper.
    public let suffix: String

    public init(
        _ text: String,
        style: Style = Style(foreground: .black, background: .cyan),
        prefix: String = " ",
        suffix: String = " "
    ) {
        self.text = text
        self.style = style
        self.prefix = prefix
        self.suffix = suffix
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let content = prefix + text + suffix
        let clipped = String(Array(content).prefix(width))
        let padded = clipped + String(repeating: " ", count: Swift.max(0, width - clipped.count))

        var result = StyleRenderer.apply(padded, style: style) + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: .default)
            for _ in 1..<height {
                result += blank + "\n"
            }
        }
        return result
    }
}
