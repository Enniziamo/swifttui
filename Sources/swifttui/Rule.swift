// MARK: - Rule Widget

import Foundation

/// A horizontal divider line, optionally labeled with a title.
///
/// The rule fills the first row of the render rect with `symbol`, and can place
/// a title at the start, center, or end. Extra rows in the rect are padded with
/// spaces so the widget composes predictably with other layout.
public struct Rule: Widget {
    /// Optional title displayed on the rule.
    public let title: String?
    /// Alignment of the title along the rule.
    public let alignment: Alignment
    /// Style applied to the rule and title.
    public let style: Style
    /// Character repeated to draw the line.
    public let symbol: Character

    public init(
        title: String? = nil,
        alignment: Alignment = .start,
        style: Style = Style(),
        symbol: Character = "─"
    ) {
        self.title = title
        self.alignment = alignment
        self.style = style
        self.symbol = symbol
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let line: String
        if let title, !title.isEmpty {
            let label = " \(title) "
            let labelChars = Array(label)
            if labelChars.count >= width {
                line = String(labelChars.prefix(width))
            } else {
                let remaining = width - labelChars.count
                let leftCount: Int
                switch alignment {
                case .start:
                    leftCount = 0
                case .center:
                    leftCount = remaining / 2
                case .end:
                    leftCount = remaining
                }
                let rightCount = remaining - leftCount
                line = String(repeating: String(symbol), count: leftCount)
                    + label
                    + String(repeating: String(symbol), count: rightCount)
            }
        } else {
            line = String(repeating: String(symbol), count: width)
        }

        var result = StyleRenderer.apply(line, style: style) + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: Style())
            for _ in 1..<height {
                result += blank + "\n"
            }
        }
        return result
    }
}
