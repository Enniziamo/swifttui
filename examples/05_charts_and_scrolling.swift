// Step 5: Sparkline (Feature 5) and Scrollbar (Feature 6)
//
// Sparkline draws numeric trends using block characters.
// Scrollbar shows a thumb whose size and position follow the scroll state.

import swifttui

// 1. Sparkline with automatic scaling (largest value = tallest symbol).
let requests = Sparkline([1, 3, 2, 7, 5, 9, 4, 8, 6, 10])
print("Request trend (auto scale):")
print(requests.render(in: Rect(x: 0, y: 0, width: 20, height: 1)), terminator: "")

// Fixed maximum lets different sparklines share the same scale.
let bounded = Sparkline(
    [-2, 0, 5, 25, 10],
    maximum: 10,
    style: Style(foreground: .yellow),
    symbols: [" ", "▄", "█"]
)
print("Fixed maximum 10 with custom symbols:")
print(bounded.render(in: Rect(x: 0, y: 0, width: 10, height: 1)), terminator: "")

// 2. Vertical scrollbar: 25 visible lines out of 100, scrolled to line 15.
let vertical = Scrollbar(
    orientation: .vertical,
    position: 15,
    contentLength: 100,
    viewportLength: 25
)
print("Vertical scrollbar next to a list:")
for (index, line) in vertical.render(in: Rect(x: 0, y: 0, width: 1, height: 8))
    .components(separatedBy: "\n").dropLast().enumerated() {
    let plain = StyleRenderer.visibleLength(of: line)
    print("\(line) \(String(repeating: " ", count: plain))row \(index)")
}

// 3. Horizontal scrollbar: 5 visible columns out of 20, at offset 0.
let horizontal = Scrollbar(
    orientation: .horizontal,
    position: 0,
    contentLength: 20,
    viewportLength: 5,
    trackSymbol: "·",
    thumbSymbol: "="
)
print("Horizontal scrollbar:")
print(horizontal.render(in: Rect(x: 0, y: 0, width: 20, height: 1)), terminator: "")
