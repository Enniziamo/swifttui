// MARK: - BarChart Widget

import Foundation

/// A single bar entry for `BarChart`.
public struct BarChartItem: Equatable, Sendable {
    /// Label shown next to the bar.
    public let label: String
    /// Numeric value represented by the bar.
    public let value: Double
    /// Optional style override for this bar.
    public let style: Style?

    public init(_ label: String, value: Double, style: Style? = nil) {
        self.label = label
        self.value = value
        self.style = style
    }
}

/// A horizontal bar chart widget.
///
/// Each item renders as `label  [bar] value` (value display optional). Bar
/// lengths are scaled relative to `maximum` (or the largest item value).
public struct BarChart: Widget {
    /// Items to display, one per row.
    public let items: [BarChartItem]
    /// Optional fixed maximum used for scaling. Defaults to the largest value.
    public let maximum: Double?
    /// Style used for labels and default bars.
    public let style: Style
    /// Style used for numeric value text.
    public let valueStyle: Style
    /// Character used to draw bars.
    public let barChar: Character
    /// Whether to show numeric values.
    public let showValues: Bool

    public init(
        _ items: [BarChartItem],
        maximum: Double? = nil,
        style: Style = Style(foreground: .cyan),
        valueStyle: Style = Style(foreground: .white, modifier: .dim),
        barChar: Character = "█",
        showValues: Bool = true
    ) {
        self.items = items
        self.maximum = maximum
        self.style = style
        self.valueStyle = valueStyle
        self.barChar = barChar
        self.showValues = showValues
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let visibleItems = Array(items.prefix(height))
        let labelWidth = Swift.min(width / 3, visibleItems.map { $0.label.count }.max() ?? 0)
        let maxValue = Swift.max(0, maximum ?? visibleItems.map { sanitize($0.value) }.max() ?? 0)

        var result = ""
        for row in 0..<height {
            if row < visibleItems.count {
                let item = visibleItems[row]
                result += renderRow(item: item, width: width, labelWidth: labelWidth, maxValue: maxValue) + "\n"
            } else {
                result += StyleRenderer.apply(String(repeating: " ", count: width), style: .default) + "\n"
            }
        }
        return result
    }

    private func renderRow(item: BarChartItem, width: Int, labelWidth: Int, maxValue: Double) -> String {
        let label = fit(item.label, width: labelWidth, alignment: .end)
        let valueText = showValues ? formatValue(item.value) : ""
        let valueWidth = valueText.isEmpty ? 0 : valueText.count + 1
        let separator = labelWidth > 0 ? " " : ""
        let barWidth = Swift.max(0, width - labelWidth - separator.count - valueWidth)

        let ratio: Double
        if maxValue > 0 {
            ratio = Swift.min(1.0, Swift.max(0.0, sanitize(item.value) / maxValue))
        } else {
            ratio = 0
        }
        let filled = Int((Double(barWidth) * ratio).rounded(.down))
        let bar = String(repeating: String(barChar), count: Swift.max(0, filled))
            + String(repeating: " ", count: Swift.max(0, barWidth - filled))

        let barStyle = item.style ?? style
        var segments: [(text: String, style: Style)] = []
        if labelWidth > 0 {
            segments.append((label, style))
            segments.append((separator, .default))
        }
        if barWidth > 0 {
            segments.append((bar, barStyle))
        }
        if !valueText.isEmpty {
            segments.append((" " + valueText, valueStyle))
        }

        let rendered = StyleRenderer.render(segments)
        let visible = StyleRenderer.visibleLength(of: rendered)
        if visible < width {
            return rendered + String(repeating: " ", count: width - visible)
        }
        return rendered
    }

    private func fit(_ text: String, width: Int, alignment: Alignment) -> String {
        guard width > 0 else { return "" }
        let chars = Array(text)
        if chars.count == width { return text }
        if chars.count < width {
            let padding = String(repeating: " ", count: width - chars.count)
            switch alignment {
            case .start: return text + padding
            case .center:
                let left = (width - chars.count) / 2
                return String(repeating: " ", count: left) + text + String(repeating: " ", count: width - chars.count - left)
            case .end: return padding + text
            }
        }
        return String(chars.suffix(width))
    }

    private func formatValue(_ value: Double) -> String {
        let safe = sanitize(value)
        if safe.rounded() == safe {
            return String(Int(safe))
        }
        return String(format: "%.1f", safe)
    }

    private func sanitize(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return Swift.max(0, value)
    }
}
