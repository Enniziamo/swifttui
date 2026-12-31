// MARK: - Text Widget

import Foundation

/// A single styled span of text.
public struct TextSpan: Equatable, Sendable {
    /// The span content.
    public let text: String
    /// The style applied to the span.
    public let style: Style

    public init(_ text: String, style: Style = Style()) {
        self.text = text
        self.style = style
    }
}

/// A multi-span text widget that renders styled runs on a single line per row.
///
/// Adjacent spans with identical styles are merged during rendering. Text is
/// clipped to the available width and padded to fill the rect, making it easy to
/// compose inline-styled labels inside other widgets.
public struct Text: Widget {
    /// The spans to render in order.
    public let spans: [TextSpan]
    /// Alignment of the composed line within the rect width.
    public let alignment: Alignment

    public init(_ spans: [TextSpan], alignment: Alignment = .start) {
        self.spans = spans
        self.alignment = alignment
    }

    public init(_ text: String, style: Style = Style(), alignment: Alignment = .start) {
        self.spans = [TextSpan(text, style: style)]
        self.alignment = alignment
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let clipped = clip(spans: spans, to: width)
        let contentWidth = clipped.reduce(0) { $0 + $1.text.count }
        let padding = Swift.max(0, width - contentWidth)
        let leftPad: Int
        switch alignment {
        case .start:
            leftPad = 0
        case .center:
            leftPad = padding / 2
        case .end:
            leftPad = padding
        }
        let rightPad = padding - leftPad

        var segments: [(text: String, style: Style)] = []
        if leftPad > 0 {
            segments.append((String(repeating: " ", count: leftPad), .default))
        }
        for span in clipped where !span.text.isEmpty {
            segments.append((span.text, span.style))
        }
        if rightPad > 0 {
            segments.append((String(repeating: " ", count: rightPad), .default))
        }

        if segments.isEmpty {
            segments.append((String(repeating: " ", count: width), .default))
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

    private func clip(spans: [TextSpan], to width: Int) -> [TextSpan] {
        guard width > 0 else { return [] }
        var remaining = width
        var result: [TextSpan] = []
        result.reserveCapacity(spans.count)

        for span in spans {
            guard remaining > 0 else { break }
            let chars = Array(span.text)
            if chars.isEmpty { continue }
            if chars.count <= remaining {
                result.append(span)
                remaining -= chars.count
            } else {
                result.append(TextSpan(String(chars.prefix(remaining)), style: span.style))
                remaining = 0
            }
        }

        return result
    }
}
