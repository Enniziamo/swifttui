import Testing
@testable import swifttui

// MARK: - Feature 11: BarChart

@Test func testBarChartRendersBarsAndValues() async throws {
    let chart = BarChart([
        BarChartItem("A", value: 5),
        BarChartItem("B", value: 10)
    ], maximum: 10, barChar: "#")
    let lines = plainLines(chart.render(in: Rect(x: 0, y: 0, width: 12, height: 2)))
    #expect(lines.count == 2)
    #expect(lines[0].contains("A"))
    #expect(lines[0].contains("5"))
    #expect(lines[1].contains("B"))
    #expect(lines[1].contains("10"))
    // Bar for B (max) should be longer than bar for A (half).
    let aBar = lines[0].filter { $0 == "#" }.count
    let bBar = lines[1].filter { $0 == "#" }.count
    #expect(bBar > aBar)
    #expect(bBar > 0)
}

@Test func testBarChartClipsAndHandlesEmpty() async throws {
    let chart = BarChart([BarChartItem("LongLabel", value: 3)], maximum: 3, showValues: false)
    let lines = plainLines(chart.render(in: Rect(x: 0, y: 0, width: 8, height: 1)))
    #expect(StyleRenderer.visibleLength(of: lines[0]) == 8)
    #expect(BarChart([]).render(in: Rect.zero) == "")
}

// MARK: - Feature 12: ListWidget

@Test func testListWidgetScrollsToSelection() async throws {
    let list = ListWidget(items: ["One", "Two", "Three", "Four"], selectedIndex: 3, offset: 0)
    let lines = plainLines(list.render(in: Rect(x: 0, y: 0, width: 10, height: 2)))
    #expect(lines.count == 2)
    #expect(lines[1].contains("Four"))
    #expect(lines[1].contains(">"))
}

@Test func testListWidgetRendersPaddingAndEmpty() async throws {
    let list = ListWidget(items: ["A"], selectedIndex: 0)
    let lines = plainLines(list.render(in: Rect(x: 0, y: 0, width: 5, height: 2)))
    #expect(lines[0].contains("> A"))
    #expect(lines[1] == "     ")
    #expect(ListWidget(items: ["A"]).render(in: Rect.zero) == "")
}

// MARK: - Feature 13: Tree

@Test func testTreeRendersHierarchy() async throws {
    let tree = Tree([
        TreeNode("root", children: [
            TreeNode("child"),
            TreeNode("group", children: [TreeNode("leaf")], expanded: false)
        ], expanded: true)
    ])
    let lines = plainLines(tree.render(in: Rect(x: 0, y: 0, width: 20, height: 4)))
    #expect(lines[0].contains("v root"))
    #expect(lines[1].contains("- child"))
    #expect(lines[2].contains("> group"))
    #expect(lines.count == 4)
}

@Test func testTreeClipsAndEmpty() async throws {
    let tree = Tree([TreeNode("VeryLongName")])
    let lines = plainLines(tree.render(in: Rect(x: 0, y: 0, width: 6, height: 1)))
    #expect(lines[0] == "- Very")
    #expect(Tree([]).render(in: Rect.zero) == "")
}

// MARK: - Feature 14: Spinner

@Test func testSpinnerRendersFrameAndLabel() async throws {
    let spinner = Spinner(frameIndex: 1, label: "Loading")
    let lines = plainLines(spinner.render(in: Rect(x: 0, y: 0, width: 12, height: 1)))
    #expect(lines[0].hasPrefix("/ Loading"))
}

@Test func testSpinnerWrapsIndexAndEmpty() async throws {
    let spinner = Spinner(frameIndex: -1, frames: ["a", "b", "c"])
    let lines = plainLines(spinner.render(in: Rect(x: 0, y: 0, width: 3, height: 1)))
    #expect(lines[0] == "c  ")
    #expect(Spinner().render(in: Rect.zero) == "")
}

// MARK: - Feature 15: Canvas

@Test func testCanvasDrawingAndRender() async throws {
    var canvas = Canvas(width: 5, height: 3)
    canvas.drawHorizontalLine(y: 0, x0: 0, x1: 4, char: "-")
    canvas.drawText(x: 1, y: 1, text: "Hi")
    canvas.set(x: 0, y: 2, char: "*")
    let lines = plainLines(canvas.render(in: Rect(x: 0, y: 0, width: 5, height: 3)))
    #expect(lines[0] == "-----")
    #expect(lines[1] == " Hi  ")
    #expect(lines[2] == "*    ")
}

@Test func testCanvasClipsOutOfBoundsAndEmpty() async throws {
    var canvas = Canvas(width: 2, height: 1)
    canvas.drawText(x: 1, y: 0, text: "XYZ")
    canvas.set(x: 10, y: 10, char: "!")
    let lines = plainLines(canvas.render(in: Rect(x: 0, y: 0, width: 2, height: 1)))
    #expect(lines[0] == " X")
    #expect(Canvas(width: 1, height: 1).render(in: Rect.zero) == "")
}

/// Splits rendered output into printable lines without a trailing empty element.
private func plainLines(_ text: String) -> [String] {
    stripANSI(text).split(separator: "\n", omittingEmptySubsequences: false).dropLast().map(String.init)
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
