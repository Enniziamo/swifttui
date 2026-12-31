// Step 1: Geometry, styling, and Paragraph
//
// Every widget renders into a Rect using a Style made from Color + Modifier.
// Run after building the library (see examples/README.md).

import swifttui

// 1. Describe where a widget lives on the terminal screen.
let screen = Rect(x: 0, y: 0, width: 40, height: 6)
let point = Point(x: 5, y: 2)
print("Screen: \(screen.width)x\(screen.height), contains (5,2): \(screen.contains(point))")

// 2. Constraints turn available space into concrete sizes.
print("50% of 40 = \(Constraint.percentage(50).resolve(in: 40))")
print("min(12) in 40 = \(Constraint.min(12).resolve(in: 40))")

// 3. Styles combine a foreground color, a background color, and a modifier.
let titleStyle = Style(foreground: .cyan, modifier: .bold)
let warningStyle = Style(foreground: .yellow, background: .black, modifier: .underline)
print("Cyan bold ANSI prefix: \(StyleRenderer.prefix(for: titleStyle))")

// 4. Paragraph renders text with alignment and fills the rest of the rect.
let centered = Paragraph("Hello, swifttui!", style: titleStyle, alignment: .center)
print("\nCentered paragraph:")
print(centered.render(in: Rect(x: 0, y: 0, width: 40, height: 2)), terminator: "")

let alignedRight = Paragraph("Warning!", style: warningStyle, alignment: .end)
print("Right-aligned paragraph:")
print(alignedRight.render(in: Rect(x: 0, y: 0, width: 40, height: 1)), terminator: "")

// 5. StyleRenderer.visibleLength ignores ANSI codes when measuring lines.
let sample = StyleRenderer.apply("Hello", style: titleStyle)
print("Raw length: \(sample.count), visible length: \(StyleRenderer.visibleLength(of: sample))")
