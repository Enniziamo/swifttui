// Step 4: Table (Feature 4)
//
// Table computes column widths from headers and rows, then shrinks the widest
// columns first to fit the rect.

import swifttui

let table = Table(
    headers: ["Name", "Role", "Status"],
    rows: [
        ["Alice", "Admin", "Online"],
        ["Bob", "User", "Away"],
        ["Carol", "Editor", "Online"]
    ],
    columnSpacing: 2
)

print("Table in a 36x6 rect:")
print(table.render(in: Rect(x: 0, y: 0, width: 36, height: 6)), terminator: "")

// Narrow rects truncate cells but never exceed rect.width.
let compact = Table(
    headers: ["Column", "Value"],
    rows: [["averylongname", "123456"]],
    columnSpacing: 1,
    showHeaderSeparator: false
)
let compactRect = Rect(x: 0, y: 0, width: 14, height: 2)
let compactOutput = compact.render(in: compactRect)
print("Compact table (each line at most \(compactRect.width) visible columns):")
for line in compactOutput.components(separatedBy: "\n").dropLast() {
    print("\(StyleRenderer.visibleLength(of: line)) | \(line)")
}

// Tables also work as the child of a Block.
print("Table inside a Block:")
print(Block(table, title: "Users").render(in: Rect(x: 0, y: 0, width: 38, height: 6)), terminator: "")
