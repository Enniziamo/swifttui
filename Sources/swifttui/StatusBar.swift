// MARK: - StatusBar Widget

import Foundation

/// A single-line status bar with left, center, and right segments.
///
/// Segments are clipped to fit the available width. The center segment is
/// centered when space allows; left and right segments take priority.
public struct StatusBar: Widget {
    /// Left-aligned text.
    public let left: String
    /// Center-aligned text.
    public let center: String
    /// Right-aligned text.
    public let right: String
    /// Style for the whole bar/background.
    public let style: Style
    /// Optional style for the left segment.
    public let leftStyle: Style?
    /// Optional style for the center segment.
    public let centerStyle: Style?
    /// Optional style for the right segment.
    public let rightStyle: Style?

    public init(
        left: String = "",
        center: String = "",
        right: String = "",
        style: Style = Style(foreground: .black, background: .white),
        leftStyle: Style? = nil,
        centerStyle: Style? = nil,
        rightStyle: Style? = nil
    ) {
        self.left = left
        self.center = center
        self.right = right
        self.style = style
        self.leftStyle = leftStyle
        self.centerStyle = centerStyle
        self.rightStyle = rightStyle
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let leftChars = Array(left)
        let rightChars = Array(right)
        let centerChars = Array(center)

        let leftWidth = Swift.min(leftChars.count, width)
        let rightAvail = Swift.max(0, width - leftWidth)
        let rightWidth = Swift.min(rightChars.count, rightAvail)
        let middleAvail = Swift.max(0, width - leftWidth - rightWidth)

        let centerWidth = Swift.min(centerChars.count, middleAvail)
        let leftPadding = Swift.max(0, (middleAvail - centerWidth) / 2)
        let rightPadding = Swift.max(0, middleAvail - centerWidth - leftPadding)

        var segments: [(text: String, style: Style)] = []
        if leftWidth > 0 {
            segments.append((String(leftChars.prefix(leftWidth)), leftStyle ?? style))
        }
        if leftPadding > 0 {
            segments.append((String(repeating: " ", count: leftPadding), style))
        }
        if centerWidth > 0 {
            segments.append((String(centerChars.prefix(centerWidth)), centerStyle ?? style))
        }
        if rightPadding > 0 {
            segments.append((String(repeating: " ", count: rightPadding), style))
        }
        if rightWidth > 0 {
            let start = Swift.max(0, rightChars.count - rightWidth)
            segments.append((String(rightChars[start...]), rightStyle ?? style))
        }

        let rendered = StyleRenderer.render(segments)
        let visible = StyleRenderer.visibleLength(of: rendered)
        let line: String
        if visible < width {
            line = rendered + StyleRenderer.apply(String(repeating: " ", count: width - visible), style: style)
        } else {
            line = rendered
        }

        var result = line + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: style)
            for _ in 1..<height {
                result += blank + "\n"
            }
        }
        return result
    }
}
