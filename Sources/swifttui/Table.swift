// MARK: - Table Widget (Feature 4: Tabular Data Display)

import Foundation

/// A simple table widget for displaying rows and optional headers in aligned columns.
///
/// Column widths are derived from headers and row content, then clamped to the
/// available width. Cells are truncated when they do not fit.
public struct Table: Widget {
    /// Optional header labels shown as the first row.
    public let headers: [String]
    /// Row data. Each row may contain fewer or more cells than the header.
    public let rows: [[String]]
    /// Style applied to body rows.
    public let style: Style
    /// Style applied to the header row.
    public let headerStyle: Style
    /// Style applied to the separator line below the header.
    public let separatorStyle: Style
    /// Number of spaces between columns.
    public let columnSpacing: Int
    /// Whether to draw a separator line under the header when headers are present.
    public let showHeaderSeparator: Bool

    public init(
        headers: [String] = [],
        rows: [[String]],
        style: Style = Style(),
        headerStyle: Style = Style(foreground: .cyan, modifier: .bold),
        separatorStyle: Style = Style(foreground: .white, modifier: .dim),
        columnSpacing: Int = 2,
        showHeaderSeparator: Bool = true
    ) {
        self.headers = headers
        self.rows = rows
        self.style = style
        self.headerStyle = headerStyle
        self.separatorStyle = separatorStyle
        self.columnSpacing = Swift.max(0, columnSpacing)
        self.showHeaderSeparator = showHeaderSeparator
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let columnCount = Swift.max(headers.count, rows.map(\.count).max() ?? 0)
        guard columnCount > 0 else {
            return renderBlank(width: width, height: height)
        }

        let widths = computeColumnWidths(columnCount: columnCount, totalWidth: width)
        var lines: [(text: String, style: Style)] = []

        if !headers.isEmpty {
            lines.append((renderRow(cells: headers, widths: widths), headerStyle))
            if showHeaderSeparator {
                let separator = makeSeparator(widths: widths, totalWidth: width)
                lines.append((separator, separatorStyle))
            }
        }

        for row in rows {
            lines.append((renderRow(cells: row, widths: widths), style))
            if lines.count >= height { break }
        }

        if lines.isEmpty {
            return renderBlank(width: width, height: height)
        }

        var result = ""
        let visibleLineCount = Swift.min(height, lines.count)
        for index in 0..<visibleLineCount {
            let line = pad(lines[index].text, to: width)
            result += StyleRenderer.apply(line, style: lines[index].style) + "\n"
        }

        if visibleLineCount < height {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: style)
            for _ in visibleLineCount..<height {
                result += blank + "\n"
            }
        }

        return result
    }

    private func computeColumnWidths(columnCount: Int, totalWidth: Int) -> [Int] {
        var widths = Array(repeating: 0, count: columnCount)

        func absorb(_ cells: [String]) {
            for index in 0..<columnCount {
                let cell = index < cells.count ? cells[index] : ""
                widths[index] = Swift.max(widths[index], cell.count)
            }
        }

        if !headers.isEmpty { absorb(headers) }
        for row in rows { absorb(row) }

        let spacingTotal = columnSpacing * Swift.max(0, columnCount - 1)
        let contentWidth = Swift.max(0, totalWidth - spacingTotal)

        // Shrink columns to fit available content width while preserving as much as possible.
        var total = widths.reduce(0, +)
        while total > contentWidth && total > 0 {
            if let maxIndex = widths.indices.max(by: { widths[$0] < widths[$1] }), widths[maxIndex] > 0 {
                widths[maxIndex] -= 1
                total -= 1
            } else {
                break
            }
        }

        // If there is leftover width, give it to the last column to fill the row cleanly.
        let used = widths.reduce(0, +)
        let remaining = contentWidth - used
        if remaining > 0, !widths.isEmpty {
            widths[widths.count - 1] += remaining
        }

        // Ensure non-negative widths.
        return widths.map { Swift.max(0, $0) }
    }

    private func renderRow(cells: [String], widths: [Int]) -> String {
        var parts: [String] = []
        parts.reserveCapacity(widths.count)

        for index in 0..<widths.count {
            let raw = index < cells.count ? cells[index] : ""
            parts.append(fit(raw, width: widths[index]))
        }

        return parts.joined(separator: String(repeating: " ", count: columnSpacing))
    }

    private func makeSeparator(widths: [Int], totalWidth: Int) -> String {
        let pieces = widths.map { String(repeating: "─", count: $0) }
        let joined = pieces.joined(separator: String(repeating: " ", count: columnSpacing))
        return String(joined.prefix(totalWidth))
    }

    private func fit(_ text: String, width: Int) -> String {
        guard width > 0 else { return "" }
        if text.count == width { return text }
        if text.count < width {
            return text + String(repeating: " ", count: width - text.count)
        }
        return String(text.prefix(width))
    }

    private func pad(_ text: String, to width: Int) -> String {
        if text.count >= width { return String(text.prefix(width)) }
        return text + String(repeating: " ", count: width - text.count)
    }

    private func renderBlank(width: Int, height: Int) -> String {
        let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: style)
        return Array(repeating: blank + "\n", count: height).joined()
    }
}
