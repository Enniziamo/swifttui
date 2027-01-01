// Step 10: Spinner and Canvas
//
// Spinner renders a frame by index; Canvas provides a mutable drawing surface.

import swifttui

print("Spinner frames:")
for frame in 0..<4 {
    let spinner = Spinner(frameIndex: frame, label: "Loading...", style: Style(foreground: .magenta, modifier: .bold))
    print(spinner.render(in: Rect(x: 0, y: 0, width: 20, height: 1)), terminator: "")
}

print("\nCanvas drawing:")
var canvas = Canvas(width: 18, height: 5, fill: ".")
canvas.drawHorizontalLine(y: 0, x0: 0, x1: 17, char: "#")
canvas.drawHorizontalLine(y: 4, x0: 0, x1: 17, char: "#")
canvas.drawVerticalLine(x: 0, y0: 0, y1: 4, char: "#")
canvas.drawVerticalLine(x: 17, y0: 0, y1: 4, char: "#")
canvas.drawText(x: 4, y: 2, text: "swifttui")
print(canvas.render(in: Rect(x: 0, y: 0, width: 18, height: 5)), terminator: "")
