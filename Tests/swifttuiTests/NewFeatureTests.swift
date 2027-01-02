import Testing
@testable import swifttui

// MARK: - Feature: Checkbox

@Test func testCheckboxRendersCheckedAndUnchecked() async throws {
    let unchecked = Checkbox("Accept", isChecked: false)
    let checked = Checkbox("Accept", isChecked: true)
    let u = plainLinesNew(unchecked.render(in: Rect(x: 0, y: 0, width: 12, height: 1)))[0]
    let c = plainLinesNew(checked.render(in: Rect(x: 0, y: 0, width: 12, height: 1)))[0]
    #expect(u.hasPrefix("[ ] Accept"))
    #expect(c.hasPrefix("[x] Accept"))
}

@Test func testCheckboxEmptyRect() async throws {
    #expect(Checkbox("X").render(in: Rect.zero) == "")
}

// MARK: - Feature: RadioGroup

@Test func testRadioGroupRendersSelection() async throws {
    let group = RadioGroup(["One", "Two", "Three"], selectedIndex: 1)
    let lines = plainLinesNew(group.render(in: Rect(x: 0, y: 0, width: 10, height: 3)))
    #expect(lines[0].hasPrefix("( ) One"))
    #expect(lines[1].hasPrefix("(o) Two"))
    #expect(lines[2].hasPrefix("( ) Three"))
}

@Test func testRadioGroupClampsSelectionAndEmpty() async throws {
    let group = RadioGroup(["A", "B"], selectedIndex: 99)
    let lines = plainLinesNew(group.render(in: Rect(x: 0, y: 0, width: 6, height: 2)))
    #expect(lines[1].contains("(o) B"))
    #expect(RadioGroup([]).render(in: Rect.zero) == "")
}

// MARK: - Feature: InputField

@Test func testInputFieldRendersValueAndCursor() async throws {
    let field = InputField(value: "Hi", cursorIndex: 2, showsCursor: true)
    let line = plainLinesNew(field.render(in: Rect(x: 0, y: 0, width: 6, height: 1)))[0]
    #expect(line.hasPrefix("Hi"))
    #expect(line.count == 6)
    // Cursor at end is rendered as a space cell; total width preserved.
    #expect(line == "Hi    ")
}

@Test func testInputFieldPlaceholderAndEmptyRect() async throws {
    let field = InputField(value: "", placeholder: "Name", showsCursor: false)
    let line = plainLinesNew(field.render(in: Rect(x: 0, y: 0, width: 8, height: 1)))[0]
    #expect(line.hasPrefix("Name"))
    #expect(InputField(value: "x").render(in: Rect.zero) == "")
}

// MARK: - Feature: StatusBar

@Test func testStatusBarLayout() async throws {
    let bar = StatusBar(left: "L", center: "C", right: "R")
    let line = plainLinesNew(bar.render(in: Rect(x: 0, y: 0, width: 9, height: 1)))[0]
    #expect(line.hasPrefix("L"))
    #expect(line.hasSuffix("R"))
    #expect(line.contains("C"))
    #expect(line.count == 9)
}

@Test func testStatusBarClipsAndEmpty() async throws {
    let bar = StatusBar(left: "LEFT", center: "MID", right: "RIGHT")
    let line = plainLinesNew(bar.render(in: Rect(x: 0, y: 0, width: 6, height: 1)))[0]
    #expect(line.count == 6)
    #expect(line.hasPrefix("LEFT"))
    #expect(StatusBar().render(in: Rect.zero) == "")
}

// MARK: - Feature: Toast

@Test func testToastRendersLevelAndMessage() async throws {
    let toast = Toast("Saved", level: .success)
    let line = plainLinesNew(toast.render(in: Rect(x: 0, y: 0, width: 20, height: 1)))[0]
    #expect(line.contains("[OK]"))
    #expect(line.contains("Saved"))
}

@Test func testToastClipsAndEmpty() async throws {
    let toast = Toast("Something happened", level: .warning)
    let line = plainLinesNew(toast.render(in: Rect(x: 0, y: 0, width: 8, height: 1)))[0]
    #expect(line.count == 8)
    #expect(Toast("x").render(in: Rect.zero) == "")
}

// MARK: - Feature: Badge

@Test func testBadgeRendersContent() async throws {
    let badge = Badge("NEW")
    let line = plainLinesNew(badge.render(in: Rect(x: 0, y: 0, width: 8, height: 1)))[0]
    #expect(line.contains("NEW"))
    #expect(line.count == 8)
}

@Test func testBadgeClipsAndEmpty() async throws {
    let badge = Badge("LONGNAME")
    let line = plainLinesNew(badge.render(in: Rect(x: 0, y: 0, width: 4, height: 1)))[0]
    #expect(line == " LON")
    #expect(Badge("X").render(in: Rect.zero) == "")
}

/// Local helpers to avoid name collisions with other test files.
private func plainLinesNew(_ text: String) -> [String] {
    stripANSINew(text).split(separator: "\n", omittingEmptySubsequences: false).dropLast().map(String.init)
}

private func stripANSINew(_ text: String) -> String {
    let scalars = Array(text.unicodeScalars)
    var result = ""
    var index = 0
    while index < scalars.count {
        if scalars[index].value == 0x1B, index + 1 < scalars.count, scalars[index + 1].value == 0x5B {
            index += 2
            while index < scalars.count && !(0x40...0x7E).contains(scalars[index].value) {
                index += 1
            }
            if index < scalars.count { index += 1 }
        } else {
            result.unicodeScalars.append(scalars[index])
            index += 1
        }
    }
    return result
}
