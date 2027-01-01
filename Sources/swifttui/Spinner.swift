// MARK: - Spinner Widget

import Foundation

/// A small animated spinner widget.
///
/// `Spinner` renders a single frame selected by `frameIndex`. Applications can
/// advance the frame over time to animate activity indicators.
public struct Spinner: Widget {
    /// The frame index (can be any integer; it wraps around `frames.count`).
    public let frameIndex: Int
    /// Optional label displayed after the spinner glyph.
    public let label: String?
    /// Frame characters used for the animation.
    public let frames: [Character]
    /// Style applied to the spinner glyph.
    public let style: Style
    /// Style applied to the label.
    public let labelStyle: Style

    public init(
        frameIndex: Int = 0,
        label: String? = nil,
        frames: [Character] = ["|", "/", "-", "\\"],
        style: Style = Style(foreground: .cyan, modifier: .bold),
        labelStyle: Style = Style()
    ) {
        self.frameIndex = frameIndex
        self.label = label
        self.frames = frames.isEmpty ? ["|", "/", "-", "\\"] : frames
        self.style = style
        self.labelStyle = labelStyle
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let count = frames.count
        let normalized = ((frameIndex % count) + count) % count
        let glyph = String(frames[normalized])

        var segments: [(text: String, style: Style)] = [(glyph, style)]
        var used = glyph.count

        if let label, !label.isEmpty, used < width {
            let prefix = " "
            if used + prefix.count < width {
                segments.append((prefix, .default))
                used += prefix.count
                let remaining = width - used
                let labelText = String(Array(label).prefix(remaining))
                segments.append((labelText, labelStyle))
                used += labelText.count
            }
        }

        if used < width {
            segments.append((String(repeating: " ", count: width - used), .default))
        }

        var result = StyleRenderer.render(segments) + "\n"
        if height > 1 {
            let blank = StyleRenderer.apply(String(repeating: " ", count: width), style: .default)
            for _ in 1..<height {
                result += blank + "\n"
            }
        }
        return result
    }
}
