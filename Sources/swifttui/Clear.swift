// MARK: - Clear Widget

import Foundation

/// A widget that fills its render rect with spaces.
///
/// `Clear` is useful for erasing an area before rendering other content, or as a
/// simple placeholder in layouts.
public struct Clear: Widget {
    /// Style applied to the cleared area.
    public let style: Style

    public init(style: Style = Style()) {
        self.style = style
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let line = StyleRenderer.apply(String(repeating: " ", count: width), style: style) + "\n"
        return String(repeating: line, count: height)
    }
}
