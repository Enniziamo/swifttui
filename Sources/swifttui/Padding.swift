// MARK: - Padding Widget

import Foundation

/// Insets applied around a widget's content.
public struct Insets: Equatable, Sendable {
    public var top: Int
    public var right: Int
    public var bottom: Int
    public var left: Int

    public init(top: Int = 0, right: Int = 0, bottom: Int = 0, left: Int = 0) {
        self.top = Swift.max(0, top)
        self.right = Swift.max(0, right)
        self.bottom = Swift.max(0, bottom)
        self.left = Swift.max(0, left)
    }

    public init(horizontal: Int = 0, vertical: Int = 0) {
        self.init(top: vertical, right: horizontal, bottom: vertical, left: horizontal)
    }

    public init(_ all: Int) {
        self.init(top: all, right: all, bottom: all, left: all)
    }

    public static let zero = Insets()
}

/// A layout widget that renders a child inside an inset area.
///
/// The child is rendered into the rect reduced by `insets`. The padding area is
/// filled with spaces so the output always occupies the full input rect.
public struct Padding: Widget {
    /// Insets applied around the child.
    public let insets: Insets
    /// The wrapped child widget.
    public let child: AnyWidget

    public init(_ insets: Insets, child: some Widget) {
        self.insets = insets
        self.child = AnyWidget(child)
    }

    public init(
        top: Int = 0,
        right: Int = 0,
        bottom: Int = 0,
        left: Int = 0,
        child: some Widget
    ) {
        self.init(Insets(top: top, right: right, bottom: bottom, left: left), child: child)
    }

    public init(horizontal: Int = 0, vertical: Int = 0, child: some Widget) {
        self.init(Insets(horizontal: horizontal, vertical: vertical), child: child)
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let innerWidth = Swift.max(0, width - insets.left - insets.right)
        let innerHeight = Swift.max(0, height - insets.top - insets.bottom)
        let blankLine = String(repeating: " ", count: width) + "\n"

        var result = ""
        for _ in 0..<Swift.min(insets.top, height) {
            result += blankLine
        }

        if innerHeight > 0, innerWidth > 0 {
            let innerRect = Rect(x: rect.x + insets.left, y: rect.y + insets.top, width: innerWidth, height: innerHeight)
            let childOutput = child.render(in: innerRect)
            var childLines = childOutput.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
            if childOutput.hasSuffix("\n"), childLines.last == "" {
                childLines.removeLast()
            }
            let visibleCount = Swift.min(innerHeight, childLines.count)

            for index in 0..<visibleCount {
                let line = childLines[index]
                let visible = StyleRenderer.visibleLength(of: line)
                let left = String(repeating: " ", count: insets.left)
                let rightCount = Swift.max(0, width - insets.left - visible)
                result += left + line + String(repeating: " ", count: rightCount) + "\n"
            }

            for _ in visibleCount..<innerHeight {
                result += blankLine
            }
        } else {
            let remaining = Swift.max(0, height - Swift.min(insets.top, height))
            for _ in 0..<remaining {
                result += blankLine
            }
        }

        let renderedLines = result.isEmpty ? 0 : result.split(separator: "\n", omittingEmptySubsequences: false).count - (result.hasSuffix("\n") ? 1 : 0)
        if renderedLines < height {
            for _ in renderedLines..<height {
                result += blankLine
            }
        } else if renderedLines > height {
            // Trim extra lines if child over-produced.
            let lines = result.split(separator: "\n", omittingEmptySubsequences: false).prefix(height)
            result = lines.map(String.init).joined(separator: "\n") + "\n"
        }

        return result
    }
}
