// Step 8: Rule, Text, Padding, and Clear
//
// Small composition helpers: dividers, inline-styled text, insets, and clearing.

import swifttui

let width = 36
print(Rule(title: "Profile", alignment: .center, style: Style(foreground: .brightBlack)).render(in: Rect(x: 0, y: 0, width: width, height: 1)), terminator: "")

let nameLine = Text([
    TextSpan("Name: ", style: Style(foreground: .white, modifier: .dim)),
    TextSpan("Ada Lovelace", style: Style(foreground: .cyan, modifier: .bold))
])
let roleLine = Text([
    TextSpan("Role: ", style: Style(foreground: .white, modifier: .dim)),
    TextSpan("Engineer", style: Style(foreground: .green))
])

print(Padding(horizontal: 2, vertical: 0, child: nameLine).render(in: Rect(x: 0, y: 0, width: width, height: 1)), terminator: "")
print(Padding(horizontal: 2, vertical: 0, child: roleLine).render(in: Rect(x: 0, y: 0, width: width, height: 1)), terminator: "")

print(Rule(style: Style(foreground: .brightBlack)).render(in: Rect(x: 0, y: 0, width: width, height: 1)), terminator: "")
print("Cleared area below (spaces):")
print(Clear().render(in: Rect(x: 0, y: 0, width: 10, height: 1)), terminator: "")
