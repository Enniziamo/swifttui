// MARK: - Scrollbar Widget (Feature 6: Scroll Position Indicator)

import Foundation

/// The axis along which a `Scrollbar` is drawn.
public enum ScrollbarOrientation: Equatable, Sendable, CaseIterable {
    case vertical
    case horizontal
}

/// A scrollbar widget showing a thumb's position within a scrollable area.
///
/// The thumb size is proportional to `viewportLength / contentLength` and its
/// offset along the track follows `position`. Both are clamped so the thumb
/// always stays visible inside `rect`. A vertical scrollbar draws in the first
/// column of the rect; a horizontal scrollbar draws in the first row.
public struct Scrollbar: Widget {
    /// Direction of the scrollbar.
    public let orientation: ScrollbarOrientation
    /// Current scroll offset in content units, clamped during rendering.
    public let position: Int
    /// Total length of the scrollable content.
    public let contentLength: Int
    /// Length of the currently visible portion of the content.
    public let viewportLength: Int
    /// Style applied to the track.
    public let style: Style
    /// Style applied to the thumb.
    public let thumbStyle: Style
    /// Character used for track cells.
    public let trackSymbol: Character
    /// Character used for thumb cells.
    public let thumbSymbol: Character

    public init(
        orientation: ScrollbarOrientation = .vertical,
        position: Int = 0,
        contentLength: Int,
        viewportLength: Int,
        style: Style = Style(foreground: .brightBlack),
        thumbStyle: Style = Style(foreground: .cyan, modifier: .bold),
        trackSymbol: Character? = nil,
        thumbSymbol: Character = "█"
    ) {
        self.orientation = orientation
        self.position = position
        self.contentLength = Swift.max(0, contentLength)
        self.viewportLength = Swift.max(0, viewportLength)
        self.style = style
        self.thumbStyle = thumbStyle
        self.trackSymbol = trackSymbol ?? (orientation == .vertical ? "│" : "─")
        self.thumbSymbol = thumbSymbol
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let length = orientation == .vertical ? height : width
        let thumbSize = thumbLength(in: length)
        let start = thumbStart(in: length, thumbLength: thumbSize)

        if orientation == .vertical {
            var result = ""
            let trailingSpaces = String(repeating: " ", count: width - 1)
            for row in 0..<height {
                let isThumb = row >= start && row < start + thumbSize
                let symbol = isThumb ? String(thumbSymbol) : String(trackSymbol)
                let rowStyle = isThumb ? thumbStyle : style
                result += StyleRenderer.apply(symbol, style: rowStyle) + trailingSpaces + "\n"
            }
            return result
        }

        var segments: [(text: String, style: Style)] = []
        for index in 0..<length {
            let isThumb = index >= start && index < start + thumbSize
            let cellChar: Character = isThumb ? thumbSymbol : trackSymbol
            let cellStyle: Style = isThumb ? thumbStyle : style
            if let last = segments.last, last.style == cellStyle {
                segments[segments.count - 1].text.append(cellChar)
            } else {
                segments.append((String(cellChar), cellStyle))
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

    private func thumbLength(in length: Int) -> Int {
        guard contentLength > 0, viewportLength < contentLength else { return length }
        let ratio = Double(viewportLength) / Double(contentLength)
        return Swift.max(1, Swift.min(length, Int((ratio * Double(length)).rounded())))
    }

    private func thumbStart(in length: Int, thumbLength: Int) -> Int {
        let scrollable = Swift.max(0, contentLength - viewportLength)
        let track = Swift.max(0, length - thumbLength)
        guard scrollable > 0, track > 0 else { return 0 }
        let clampedPosition = Swift.min(Swift.max(0, position), scrollable)
        let offset = Int(((Double(clampedPosition) / Double(scrollable)) * Double(track)).rounded())
        return Swift.min(track, Swift.max(0, offset))
    }
}
