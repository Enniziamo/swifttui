// MARK: - Enhanced List Widget

import Foundation

/// A stateful-friendly list widget with scrolling and optional highlight symbol.
///
/// Unlike the simple `List`, this widget keeps a `selectedIndex` and an
/// `offset` so it can render a window into long item lists.
public struct ListWidget: Widget {
    /// Items to display.
    public let items: [String]
    /// Selected item index (clamped).
    public let selectedIndex: Int
    /// First visible item index (clamped).
    public let offset: Int
    /// Style for unselected rows.
    public let style: Style
    /// Style for the selected row.
    public let selectedStyle: Style
    /// Prefix shown before the selected row.
    public let highlightSymbol: String

    public init(
        items: [String],
        selectedIndex: Int = 0,
        offset: Int = 0,
        style: Style = Style(),
        selectedStyle: Style = Style(foreground: .black, background: .cyan, modifier: .bold),
        highlightSymbol: String = "> "
    ) {
        self.items = items
        let maxIndex = Swift.max(0, items.count - 1)
        self.selectedIndex = items.isEmpty ? 0 : Swift.min(Swift.max(0, selectedIndex), maxIndex)
        let maxOffset = Swift.max(0, items.count - 1)
        self.offset = Swift.min(Swift.max(0, offset), maxOffset)
        self.style = style
        self.selectedStyle = selectedStyle
        self.highlightSymbol = highlightSymbol
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let visibleCount = height
        let start = resolvedOffset(visibleCount: visibleCount)
        let end = Swift.min(items.count, start + visibleCount)

        var result = ""
        for row in 0..<height {
            let index = start + row
            if index < end {
                let selected = index == selectedIndex
                let prefix = selected ? highlightSymbol : String(repeating: " ", count: highlightSymbol.count)
                let contentWidth = Swift.max(0, width - prefix.count)
                let text = fit(items[index], width: contentWidth)
                let line = prefix + text
                let padded = pad(line, to: width)
                let rowStyle = selected ? selectedStyle : style
                result += StyleRenderer.apply(padded, style: rowStyle) + "\n"
            } else {
                result += StyleRenderer.apply(String(repeating: " ", count: width), style: style) + "\n"
            }
        }
        return result
    }

    private func resolvedOffset(visibleCount: Int) -> Int {
        guard !items.isEmpty, visibleCount > 0 else { return 0 }
        var start = Swift.min(offset, Swift.max(0, items.count - 1))
        if selectedIndex < start {
            start = selectedIndex
        } else if selectedIndex >= start + visibleCount {
            start = selectedIndex - visibleCount + 1
        }
        let maxStart = Swift.max(0, items.count - visibleCount)
        return Swift.min(Swift.max(0, start), maxStart)
    }

    private func fit(_ text: String, width: Int) -> String {
        guard width > 0 else { return "" }
        let chars = Array(text)
        if chars.count <= width { return text }
        return String(chars.prefix(width))
    }

    private func pad(_ text: String, to width: Int) -> String {
        if text.count >= width { return String(text.prefix(width)) }
        return text + String(repeating: " ", count: width - text.count)
    }
}
