import Testing
@testable import swifttui

// MARK: - Feature 1: Gauge

@Test func testGaugeFilledAndPercentage() async throws {
    let gauge = Gauge(ratio: 0.5, filledChar: "#", unfilledChar: "-", showPercentage: true)
    let output = gauge.render(in: Rect(x: 0, y: 0, width: 10, height: 1))
    let visible = StyleRenderer.visibleLength(of: output.trimmingCharacters(in: .whitespacesAndNewlines))
    #expect(visible == 10)
    #expect(output.contains("50%"))
    #expect(output.contains("\u{001B}[32m")) // green filled style
    #expect(output.contains("\u{001B}[0m"))  // reset
}

@Test func testGaugeClampsRatio() async throws {
    let over = Gauge(ratio: 2.5, label: "Full", filledChar: "#", unfilledChar: "-")
    let under = Gauge(ratio: -1.0, label: "Empty", filledChar: "#", unfilledChar: "-")
    let overOutput = over.render(in: Rect(x: 0, y: 0, width: 8, height: 1))
    let underOutput = under.render(in: Rect(x: 0, y: 0, width: 8, height: 1))
    #expect(stripANSI(overOutput).trimmingCharacters(in: .whitespacesAndNewlines) == "##Full##")
    #expect(stripANSI(underOutput).trimmingCharacters(in: .whitespacesAndNewlines) == "-Empty--")
}

@Test func testGaugeEmptyRect() async throws {
    let gauge = Gauge(ratio: 0.5)
    #expect(gauge.render(in: Rect.zero) == "")
    #expect(gauge.render(in: Rect(x: 0, y: 0, width: 10, height: 0)) == "")
}

// MARK: - Feature 2: Tabs

@Test func testTabsSelectedStyle() async throws {
    let tabs = Tabs(["Home", "Settings", "About"], selectedIndex: 1)
    let output = tabs.render(in: Rect(x: 0, y: 0, width: 40, height: 1))
    #expect(output.contains("Home"))
    #expect(output.contains("Settings"))
    #expect(output.contains("About"))
    #expect(output.contains("\u{001B}[33m")) // yellow selected style
    #expect(output.contains("\u{001B}[1m"))  // bold selected style
}

@Test func testTabsClipsToWidth() async throws {
    let tabs = Tabs(["Alpha", "Beta", "Gamma"], selectedIndex: 0, divider: "|")
    let output = tabs.render(in: Rect(x: 0, y: 0, width: 8, height: 2))
    let lines = output.components(separatedBy: "\n")
    #expect(StyleRenderer.visibleLength(of: lines[0]) == 8)
    #expect(lines[0].contains("Alpha"))
    #expect(output.contains("\n"))
}

@Test func testTabsClampsSelectedIndex() async throws {
    let tabs = Tabs(["One", "Two"], selectedIndex: 99)
    #expect(tabs.selectedIndex == 1)
    #expect(tabs.render(in: Rect(x: 0, y: 0, width: 20, height: 1)).contains("\u{001B}[33m"))
}

// MARK: - Feature 3: TerminalInput

@Test func testTerminalInputArrowsAndControlKeys() async throws {
    let keys = TerminalInput.parseKeys("\u{001B}[A\u{001B}[B\u{001B}[C\u{001B}[D\r\t\u{007F}")
    #expect(keys == [.up, .down, .right, .left, .enter, .tab, .backspace])
}

@Test func testTerminalInputDeleteAndHomeEnd() async throws {
    let keys = TerminalInput.parseKeys("\u{001B}[3~\u{001B}[H\u{001B}[4~\u{001B}OD")
    #expect(keys == [.delete, .home, .end, .left])
}

@Test func testTerminalInputResizeReport() async throws {
    let events = TerminalInput.parse("\u{001B}[8;120;40ta")
    #expect(events == [.resize(120, 40), .key(.char("a"))])
    #expect(TerminalInput.parseKeys("\u{001B}[8;120;40ta") == [.char("a")])
}

@Test func testTerminalInputUTF8AndBytes() async throws {
    let keys = TerminalInput.parseKeys(Array("Hi🚀".utf8))
    #expect(keys == [.char("H"), .char("i"), .char("🚀")])
}

@Test func testTerminalInputIncompleteSequence() async throws {
    #expect(TerminalInput.parseKeys("\u{001B}") == [.esc])
    #expect(TerminalInput.parseKeys("\u{001B}[") == [.esc])
    #expect(TerminalInput.parseKeys("\u{001B}X") == [.esc, .char("X")])
}

// MARK: - Feature 4: Table

@Test func testTableRendersHeadersAndRows() async throws {
    let table = Table(
        headers: ["Name", "Role"],
        rows: [
            ["Alice", "Admin"],
            ["Bob", "User"]
        ]
    )
    let output = table.render(in: Rect(x: 0, y: 0, width: 20, height: 5))
    #expect(output.contains("Name"))
    #expect(output.contains("Role"))
    #expect(output.contains("Alice"))
    #expect(output.contains("Admin"))
    #expect(output.contains("─")) // header separator
}

@Test func testTableClipsToWidth() async throws {
    let table = Table(
        headers: ["Column", "Value"],
        rows: [["averylongname", "12345"]],
        columnSpacing: 1
    )
    let output = table.render(in: Rect(x: 0, y: 0, width: 10, height: 3))
    let lines = output.components(separatedBy: "\n")
    #expect(StyleRenderer.visibleLength(of: lines[0]) == 10)
    #expect(StyleRenderer.visibleLength(of: lines[1]) == 10)
}

@Test func testTableEmptyRect() async throws {
    let table = Table(headers: ["A"], rows: [["1"]])
    #expect(table.render(in: Rect.zero) == "")
}

// MARK: - Supporting Improvements

@Test func testBlockRendersChild() async throws {
    let block = Block(Paragraph("Welcome"), title: "Panel")
    let output = block.render(in: Rect(x: 0, y: 0, width: 20, height: 5))
    #expect(output.contains("Welcome"))
    #expect(output.contains("Panel"))
    #expect(StyleRenderer.visibleLength(of: "a\u{001B}[31mb\u{001B}[0m") == 2)
}

@Test func testKeyHomeAndEnd() async throws {
    #expect(Key.home == .home)
    #expect(Key.end == .end)
}

/// Removes ANSI CSI escape sequences to inspect the printable characters of a render.
private func stripANSI(_ text: String) -> String {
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
