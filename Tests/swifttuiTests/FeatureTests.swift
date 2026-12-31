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

// MARK: - Feature 5: Sparkline

@Test func testSparklineScalesValuesToSymbols() async throws {
    let sparkline = Sparkline([0, 2, 4, 6, 8], maximum: 8)
    let output = sparkline.render(in: Rect(x: 0, y: 0, width: 5, height: 1))
    #expect(stripANSI(output).trimmingCharacters(in: .whitespacesAndNewlines) == "▁▃▅▇█")
    #expect(output.contains("\u{001B}[36m")) // cyan style
    #expect(output.contains("\u{001B}[0m"))  // reset
}

@Test func testSparklineClipsWidthAndPadsHeight() async throws {
    let sparkline = Sparkline([1, 2, 3, 4], maximum: 4)
    let output = sparkline.render(in: Rect(x: 0, y: 0, width: 2, height: 2))
    let lines = plainLines(output)
    #expect(lines.count == 2)
    #expect(StyleRenderer.visibleLength(of: lines[0]) == 2)
    #expect(StyleRenderer.visibleLength(of: lines[1]) == 2)
    #expect(lines[0] == "▃▅")
}

@Test func testSparklineHandlesInvalidValuesAndCustomSymbols() async throws {
    let sparkline = Sparkline(
        [-5, .nan, .infinity, 3],
        maximum: 3,
        symbols: [" ", "x"]
    )
    let output = sparkline.render(in: Rect(x: 0, y: 0, width: 4, height: 1))
    #expect(plainLines(output)[0] == "   x")
}

@Test func testSparklineEmptyRectAndEmptyData() async throws {
    let sparkline = Sparkline([1, 2, 3])
    #expect(sparkline.render(in: Rect.zero) == "")
    #expect(sparkline.render(in: Rect(x: 0, y: 0, width: 5, height: 0)) == "")
    #expect(plainLines(Sparkline([]).render(in: Rect(x: 0, y: 0, width: 4, height: 1)))[0] == "    ")
}

// MARK: - Feature 6: Scrollbar

@Test func testScrollbarVerticalThumbPositionAndSize() async throws {
    let rect = Rect(x: 0, y: 0, width: 1, height: 8)
    let top = Scrollbar(position: 0, contentLength: 100, viewportLength: 25)
    let middle = Scrollbar(position: 37, contentLength: 100, viewportLength: 25)
    let bottom = Scrollbar(position: 75, contentLength: 100, viewportLength: 25)

    #expect(plainLines(top.render(in: rect)) == ["█", "█", "│", "│", "│", "│", "│", "│"])
    #expect(plainLines(middle.render(in: rect)) == ["│", "│", "│", "█", "█", "│", "│", "│"])
    #expect(plainLines(bottom.render(in: rect)) == ["│", "│", "│", "│", "│", "│", "█", "█"])
    #expect(top.render(in: rect).contains("\u{001B}[36m")) // cyan thumb style
}

@Test func testScrollbarHorizontal() async throws {
    let scrollbar = Scrollbar(
        orientation: .horizontal,
        position: 0,
        contentLength: 10,
        viewportLength: 5,
        trackSymbol: "·",
        thumbSymbol: "="
    )
    let lines = plainLines(scrollbar.render(in: Rect(x: 0, y: 0, width: 10, height: 2)))
    #expect(lines[0] == "=====·····")
    #expect(lines[1] == String(repeating: " ", count: 10))
}

@Test func testScrollbarClampsPositionAndViewport() async throws {
    let rect = Rect(x: 0, y: 0, width: 1, height: 4)
    let over = Scrollbar(position: 999, contentLength: 20, viewportLength: 5)
    let under = Scrollbar(position: -10, contentLength: 20, viewportLength: 5)
    let full = Scrollbar(position: 0, contentLength: 5, viewportLength: 20)
    #expect(plainLines(over.render(in: rect)) == ["│", "│", "│", "█"])
    #expect(plainLines(under.render(in: rect)) == ["█", "│", "│", "│"])
    #expect(plainLines(full.render(in: rect)) == Array(repeating: "█", count: 4))
}

@Test func testScrollbarEmptyRect() async throws {
    let scrollbar = Scrollbar(position: 1, contentLength: 10, viewportLength: 2)
    #expect(scrollbar.render(in: Rect.zero) == "")
    #expect(scrollbar.render(in: Rect(x: 0, y: 0, width: 1, height: 0)) == "")
}

// MARK: - Supporting Improvements

@Test func testBlockRendersChild() async throws {
    let block = Block(Paragraph("Welcome"), title: "Panel")
    let output = block.render(in: Rect(x: 0, y: 0, width: 20, height: 5))
    #expect(output.contains("Welcome"))
    #expect(output.contains("Panel"))
    #expect(StyleRenderer.visibleLength(of: "a\u{001B}[31mb\u{001B}[0m") == 2)
}

// MARK: - Feature 7: Rule

@Test func testRuleRendersLineAndTitle() async throws {
    let rule = Rule(title: "Info", alignment: .center)
    let output = rule.render(in: Rect(x: 0, y: 0, width: 10, height: 1))
    let line = plainLines(output)[0]
    #expect(StyleRenderer.visibleLength(of: line) == 10)
    #expect(line.contains("Info"))
    #expect(line.hasPrefix("──"))
    #expect(line.hasSuffix("──"))
}

@Test func testRuleAlignmentsAndClipping() async throws {
    let start = Rule(title: "T", alignment: .start)
    let end = Rule(title: "T", alignment: .end)
    let clipped = Rule(title: "LongTitle", alignment: .center)
    #expect(plainLines(start.render(in: Rect(x: 0, y: 0, width: 8, height: 1)))[0].hasPrefix(" T "))
    #expect(plainLines(end.render(in: Rect(x: 0, y: 0, width: 8, height: 1)))[0].hasSuffix(" T "))
    let clippedLine = plainLines(clipped.render(in: Rect(x: 0, y: 0, width: 4, height: 1)))[0]
    #expect(StyleRenderer.visibleLength(of: clippedLine) == 4)
    #expect(clippedLine == " Lon")
}

@Test func testRuleEmptyRectAndPadding() async throws {
    let rule = Rule()
    #expect(rule.render(in: Rect.zero) == "")
    let lines = plainLines(rule.render(in: Rect(x: 0, y: 0, width: 5, height: 2)))
    #expect(lines.count == 2)
    #expect(lines[0] == "─────")
    #expect(lines[1] == "     ")
}

// MARK: - Feature 8: Text (styled spans)

@Test func testTextRendersStyledSpans() async throws {
    let text = Text([
        TextSpan("Hi ", style: Style(foreground: .red)),
        TextSpan("There", style: Style(foreground: .green, modifier: .bold))
    ])
    let output = text.render(in: Rect(x: 0, y: 0, width: 10, height: 1))
    let line = plainLines(output)[0]
    #expect(line.hasPrefix("Hi There"))
    #expect(StyleRenderer.visibleLength(of: line) == 10)
    #expect(output.contains("\u{001B}[31m")) // red
    #expect(output.contains("\u{001B}[32m")) // green
    #expect(output.contains("\u{001B}[1m"))  // bold
}

@Test func testTextAlignmentAndClipping() async throws {
    let centered = Text("Hi", alignment: .center)
    let end = Text("Hi", alignment: .end)
    let clipped = Text([
        TextSpan("Hello"),
        TextSpan("World")
    ])
    #expect(plainLines(centered.render(in: Rect(x: 0, y: 0, width: 6, height: 1)))[0] == "  Hi  ")
    #expect(plainLines(end.render(in: Rect(x: 0, y: 0, width: 6, height: 1)))[0] == "    Hi")
    #expect(plainLines(clipped.render(in: Rect(x: 0, y: 0, width: 7, height: 1)))[0] == "HelloWo")
}

@Test func testTextEmptyRect() async throws {
    let text = Text("Hello")
    #expect(text.render(in: Rect.zero) == "")
}

// MARK: - Feature 9: Padding

@Test func testPaddingInsetsChild() async throws {
    let padded = Padding(Insets(top: 1, right: 1, bottom: 1, left: 2), child: Paragraph("Hi"))
    let output = padded.render(in: Rect(x: 0, y: 0, width: 8, height: 4))
    let lines = plainLines(output)
    #expect(lines.count == 4)
    #expect(lines[0] == "        ")
    #expect(lines[1].hasPrefix("  Hi"))
    #expect(StyleRenderer.visibleLength(of: lines[1]) == 8)
    #expect(lines[3] == "        ")
}

@Test func testPaddingHandlesSmallRect() async throws {
    let padded = Padding(Insets(2), child: Paragraph("X"))
    let output = padded.render(in: Rect(x: 0, y: 0, width: 3, height: 2))
    let lines = plainLines(output)
    #expect(lines == ["   ", "   "])
    #expect(Padding(Insets(1), child: Paragraph("X")).render(in: Rect.zero) == "")
}

@Test func testPaddingConvenienceInit() async throws {
    let padded = Padding(horizontal: 1, vertical: 0, child: Text("AB"))
    let lines = plainLines(padded.render(in: Rect(x: 0, y: 0, width: 5, height: 1)))
    #expect(lines[0] == " AB  ")
}

// MARK: - Feature 10: Clear

@Test func testClearFillsArea() async throws {
    let clear = Clear()
    let lines = plainLines(clear.render(in: Rect(x: 0, y: 0, width: 4, height: 2)))
    #expect(lines == ["    ", "    "])
}

@Test func testClearWithStyleAndEmptyRect() async throws {
    let clear = Clear(style: Style(background: .blue))
    let output = clear.render(in: Rect(x: 0, y: 0, width: 3, height: 1))
    #expect(output.contains("\u{001B}[44m"))
    #expect(plainLines(output)[0] == "   ")
    #expect(Clear().render(in: Rect.zero) == "")
}

@Test func testKeyHomeAndEnd() async throws {
    #expect(Key.home == .home)
    #expect(Key.end == .end)
}

/// Splits rendered output into printable lines without a trailing empty element.
private func plainLines(_ text: String) -> [String] {
    stripANSI(text).components(separatedBy: "\n").dropLast()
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
