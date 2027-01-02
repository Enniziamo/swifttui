// MARK: - RadioGroup Widget

import Foundation

/// A vertical radio-button group with a single selected option.
public struct RadioGroup: Widget {
    /// Option labels.
    public let options: [String]
    /// Selected option index (clamped).
    public let selectedIndex: Int
    /// Style for unselected options.
    public let style: Style
    /// Style for the selected option.
    public let selectedStyle: Style
    /// Marker for the selected option.
    public let selectedMarker: String
    /// Marker for unselected options.
    public let unselectedMarker: String

    public init(
        _ options: [String],
        selectedIndex: Int = 0,
        style: Style = Style(),
        selectedStyle: Style = Style(foreground: .cyan, modifier: .bold),
        selectedMarker: String = "(o)",
        unselectedMarker: String = "( )"
    ) {
        self.options = options
        let maxIndex = Swift.max(0, options.count - 1)
        self.selectedIndex = options.isEmpty ? 0 : Swift.min(Swift.max(0, selectedIndex), maxIndex)
        self.style = style
        self.selectedStyle = selectedStyle
        self.selectedMarker = selectedMarker
        self.unselectedMarker = unselectedMarker
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        var result = ""
        for row in 0..<height {
            if row < options.count {
                let selected = row == selectedIndex
                let marker = selected ? selectedMarker : unselectedMarker
                let rowStyle = selected ? selectedStyle : style
                let prefix = marker + " "
                let label = fit(options[row], width: Swift.max(0, width - prefix.count))
                let line = pad(prefix + label, to: width)
                result += StyleRenderer.apply(line, style: rowStyle) + "\n"
            } else {
                result += StyleRenderer.apply(String(repeating: " ", count: width), style: .default) + "\n"
            }
        }
        return result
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
