// MARK: - Checkbox Widget

import Foundation

/// A checkbox widget displaying a checked/unchecked marker and label.
public struct Checkbox: Widget {
    /// The label displayed next to the checkbox.
    public let label: String
    /// Whether the checkbox is checked.
    public let isChecked: Bool
    /// Style used for the marker and label.
    public let style: Style
    /// Style used when checked (defaults to `style`).
    public let checkedStyle: Style?
    /// Marker shown when checked.
    public let checkedMarker: String
    /// Marker shown when unchecked.
    public let uncheckedMarker: String

    public init(
        _ label: String,
        isChecked: Bool = false,
        style: Style = Style(),
        checkedStyle: Style? = nil,
        checkedMarker: String = "[x]",
        uncheckedMarker: String = "[ ]"
    ) {
        self.label = label
        self.isChecked = isChecked
        self.style = style
        self.checkedStyle = checkedStyle
        self.checkedMarker = checkedMarker
        self.uncheckedMarker = uncheckedMarker
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let marker = isChecked ? checkedMarker : uncheckedMarker
        let activeStyle = isChecked ? (checkedStyle ?? style) : style
        let prefix = marker + " "
        let labelWidth = Swift.max(0, width - prefix.count)
        let labelText = fit(label, width: labelWidth)
        let line = prefix + labelText
        let padded = pad(line, to: width)

        var result = StyleRenderer.apply(padded, style: activeStyle) + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: .default)
            for _ in 1..<height {
                result += blank + "\n"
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
