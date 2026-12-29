// MARK: - Tabs Widget (Feature 2: Tab Bar)

import Foundation

/// A horizontal tab bar with a selectable highlighted tab.
///
/// Titles are joined by `divider` and clipped to the available width so that
/// rendering never overflows the given rectangle.
public struct Tabs: Widget {
    /// The tab titles in display order.
    public let titles: [String]
    /// Index of the currently selected tab, clamped to a valid range.
    public let selectedIndex: Int
    /// Style applied to unselected tabs and dividers.
    public let style: Style
    /// Style applied to the selected tab.
    public let selectedStyle: Style
    /// Text placed between adjacent tabs.
    public let divider: String

    public init(
        _ titles: [String],
        selectedIndex: Int = 0,
        style: Style = Style(),
        selectedStyle: Style = Style(foreground: .yellow, modifier: .bold),
        divider: String = " │ "
    ) {
        self.titles = titles
        self.selectedIndex = Swift.max(0, Swift.min(selectedIndex, Swift.max(0, titles.count - 1)))
        self.style = style
        self.selectedStyle = selectedStyle
        self.divider = divider
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        var segments: [(text: String, style: Style)] = []
        var used = 0

        for (index, title) in titles.enumerated() {
            if index > 0 {
                let dividerChars = Array(divider)
                let allowed = Swift.min(dividerChars.count, Swift.max(0, width - used))
                if allowed == 0 { break }
                segments.append((String(dividerChars.prefix(allowed)), style))
                used += allowed
            }

            let remaining = Swift.max(0, width - used)
            if remaining == 0 { break }

            let titleChars = Array(title)
            let allowed = Swift.min(titleChars.count, remaining)
            let tabStyle = index == selectedIndex ? selectedStyle : style
            segments.append((String(titleChars.prefix(allowed)), tabStyle))
            used += allowed
            if used >= width { break }
        }

        var line = StyleRenderer.render(segments)
        let padding = Swift.max(0, width - used)
        if padding > 0 {
            line += StyleRenderer.apply(String(repeating: " ", count: padding), style: style)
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
