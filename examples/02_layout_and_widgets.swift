// Step 2: Core widgets, borders, and layout helpers
//
// Block wraps any Widget (via AnyWidget) and draws a title and border.
// Buttons hold an onPress closure; List highlights a selectedIndex.

import swifttui

let panelRect = Rect(x: 0, y: 0, width: 34, height: 7)

// 1. Block adds a border and a title around a child widget.
let menu = List(
    ["Dashboard", "Reports", "Settings", "Quit"],
    selectedIndex: 1
)
let panel = Block(menu, title: "Main Menu", titleAlignment: .center)
print("Block wrapping a List:")
print(panel.render(in: panelRect), terminator: "")

// 2. A Button is a styled label with an action closure.
// An app stores the closure and invokes it when the user presses Enter on the button.
let saveAction: @Sendable () -> Void = {
    print("Save action triggered")
}
let button = Button(" [ Save ] ", style: Style(foreground: .green, modifier: .bold), onPress: saveAction)
saveAction()
print(button.render(in: Rect(x: 0, y: 0, width: 20, height: 1)), terminator: "")

// 3. Frame renders a styled background across a whole screen region.
let background = Frame(rect: Rect(x: 0, y: 0, width: 20, height: 1), style: .primaryBackground(.blue))
print("Styled frame background (spaces shown as blanks):")
print(background.renderBackground())

// 4. Layout helpers measure rendered widgets and return the occupied Rect.
let stack = verticalLayout([
    Paragraph("Line one"),
    Paragraph("Line two"),
    Paragraph("Line three")
], spacing: 0, inset: Rect(x: 0, y: 0, width: 30, height: 3))
print("verticalLayout used height: \(stack.height)")

let grid = gridLayout([
    Paragraph("A"), Paragraph("B"), Paragraph("C"), Paragraph("D")
], columns: 2, spacing: 2, inset: Rect(x: 0, y: 0, width: 20, height: 4))
print("gridLayout used size: \(grid.width)x\(grid.height)")
