// Step 6: TerminalInput (Feature 3), Key, and Event
//
// TerminalInput converts raw terminal bytes (UTF-8 + ANSI escape sequences)
// into Event values. parseKeys is a convenience that drops non-key events.

import swifttui

// 1. Mixed input: arrow up, Delete, the letter "a", Enter, and a resize report.
let raw = "\u{001B}[A\u{001B}[3~a\r\u{001B}[8;100;40t"
let events = TerminalInput.parse(raw)
print("Parsed events:")
for event in events {
    print("  \(event)")
}

// 2. parseKeys keeps only key presses.
let keys = TerminalInput.parseKeys(raw)
print("Keys only: \(keys)")

// 3. Feed a sequence of keys into simple application state.
var selected = 0
let items = ["Home", "Library", "Settings"]
let typedInput = "\u{001B}[B\u{001B}[B\u{001B}[A"
for key in TerminalInput.parseKeys(typedInput) {
    switch key {
    case .down: selected = min(selected + 1, items.count - 1)
    case .up:   selected = max(selected - 1, 0)
    default:    break
    }
}
print("\nSelection after down, down, up: \(items[selected])")
print(List(items, selectedIndex: selected).render(in: Rect(x: 0, y: 0, width: 20, height: 3)), terminator: "")

// 4. UTF-8 and incomplete sequences are handled safely.
print("UTF-8 keys: \(TerminalInput.parseKeys(Array("Hi🚀".utf8)))")
print("Incomplete escape: \(TerminalInput.parseKeys("\u{001B}["))")
