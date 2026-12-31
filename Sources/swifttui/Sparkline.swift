// MARK: - Sparkline Widget (Feature 5: Compact Trend Bars)

import Foundation

/// A compact bar-graph widget for visualizing a sequence of numeric values.
///
/// Each value occupies one column and is mapped to a block symbol from `symbols`
/// according to its ratio against `maximum`. Values are clamped to `0...maximum`;
/// negative and non-finite values are treated as zero. Data is clipped to
/// `rect.width`, and any extra rows are padded with spaces.
public struct Sparkline: Widget {
    /// The data points, one per column (left to right).
    public let values: [Double]
    /// Optional upper bound used to scale the symbols. Defaults to the largest value.
    public let maximum: Double?
    /// Style applied to the rendered bars.
    public let style: Style
    /// Symbols ordered from lowest to highest bar height.
    public let symbols: [Character]

    public init(
        _ values: [Double],
        maximum: Double? = nil,
        style: Style = Style(foreground: .cyan),
        symbols: [Character] = ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"]
    ) {
        self.values = values
        self.maximum = maximum
        self.style = style
        self.symbols = symbols.isEmpty
            ? ["▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"]
            : symbols
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let dataMax = values.map { $0.isFinite ? Swift.max(0, $0) : 0 }.max() ?? 0
        let scale = Swift.max(0, maximum ?? dataMax)
        let topIndex = symbols.count - 1
        let columnCount = Swift.min(width, values.count)

        var line = ""
        line.reserveCapacity(width)
        for index in 0..<columnCount {
            let value = values[index]
            let level: Int
            if scale > 0, value.isFinite {
                let ratio = Swift.min(1.0, Swift.max(0.0, value / scale))
                level = Swift.min(topIndex, Int((ratio * Double(symbols.count)).rounded(.down)))
            } else {
                level = 0
            }
            line.append(symbols[level])
        }
        line += String(repeating: " ", count: width - columnCount)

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
