// MARK: - Gauge Widget (Feature 1: Progress Display)

import Foundation

/// A horizontal progress bar widget for displaying a ratio between 0.0 and 1.0.
///
/// The bar is drawn with `filledChar` for the completed portion and `unfilledChar`
/// for the remainder. A centered overlay shows either a custom `label` or the
/// percentage (when `showPercentage` is enabled).
public struct Gauge: Widget {
    /// Completion ratio, clamped to `0.0...1.0` when rendered.
    public let ratio: Double
    /// Optional text drawn over the center of the bar.
    public let label: String?
    /// Style used for the filled portion of the bar.
    public let filledStyle: Style
    /// Style used for the unfilled portion of the bar.
    public let unfilledStyle: Style
    /// Style used for the centered label or percentage text.
    public let labelStyle: Style
    /// Character used for filled cells.
    public let filledChar: Character
    /// Character used for unfilled cells.
    public let unfilledChar: Character
    /// Whether to show an automatic percentage label when no custom label is given.
    public let showPercentage: Bool

    public init(
        ratio: Double,
        label: String? = nil,
        filledStyle: Style = Style(foreground: .green),
        unfilledStyle: Style = Style(foreground: .brightBlack),
        labelStyle: Style = Style(foreground: .white, modifier: .bold),
        filledChar: Character = "█",
        unfilledChar: Character = "░",
        showPercentage: Bool = true
    ) {
        self.ratio = ratio
        self.label = label
        self.filledStyle = filledStyle
        self.unfilledStyle = unfilledStyle
        self.labelStyle = labelStyle
        self.filledChar = filledChar
        self.unfilledChar = unfilledChar
        self.showPercentage = showPercentage
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let clampedRatio = ratio.isFinite ? Swift.min(1.0, Swift.max(0.0, ratio)) : 0.0
        let filledCount = Int((clampedRatio * Double(width)).rounded())

        var cells: [(char: Character, style: Style)] = []
        cells.reserveCapacity(width)
        for index in 0..<width {
            cells.append(index < filledCount
                ? (filledChar, filledStyle)
                : (unfilledChar, unfilledStyle))
        }

        // Overlay the centered label (or auto-generated percentage) onto the bar cells.
        let overlay = label ?? (showPercentage ? "\(Int((clampedRatio * 100).rounded()))%" : nil)
        if let overlay, !overlay.isEmpty {
            let labelChars = Array(overlay)
            let start = Swift.max(0, (width - labelChars.count) / 2)
            for (offset, char) in labelChars.enumerated() {
                let index = start + offset
                if index < width {
                    cells[index] = (char, labelStyle)
                }
            }
        }

        // Merge adjacent cells with the same style into single ANSI runs.
        var segments: [(text: String, style: Style)] = []
        for cell in cells {
            if let last = segments.last, last.style == cell.style {
                segments[segments.count - 1].text.append(cell.char)
            } else {
                segments.append((String(cell.char), cell.style))
            }
        }

        var result = StyleRenderer.render(segments) + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: Style())
            for _ in 1..<height {
                result += blank + "\n"
            }
        }
        return result
    }
}
