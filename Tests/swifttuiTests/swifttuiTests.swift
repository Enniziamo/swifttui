import Testing
@testable import swifttui

@Test func testRectInitialization() async throws {
    let rect = Rect(x: 5, y: 10, width: 20, height: 15)
    #expect(rect.x == 5)
    #expect(rect.y == 10)
    #expect(rect.width == 20)
    #expect(rect.height == 15)
}

@Test func testRectZero() async throws {
    let rect = Rect.zero
    #expect(rect.isEmpty)
    #expect(rect.width == 0)
    #expect(rect.height == 0)
}

@Test func testRectContains() async throws {
    let rect = Rect(x: 2, y: 3, width: 10, height: 5)
    #expect(rect.contains(Point(x: 5, y: 4)))
    #expect(!rect.contains(Point(x: 0, y: 0)))
    #expect(!rect.contains(Point(x: 15, y: 5)))
}

@Test func testRectUnion() async throws {
    let rect1 = Rect(x: 0, y: 0, width: 5, height: 5)
    let rect2 = Rect(x: 3, y: 3, width: 5, height: 5)
    let union = rect1.union(rect2)
    #expect(union.x == 0)
    #expect(union.y == 0)
    #expect(union.width == 8)
    #expect(union.height == 8)
}

@Test func testPointInit() async throws {
    let p = Point(x: 10, y: 20)
    #expect(p.x == 10)
    #expect(p.y == 20)
}

@Test func testSizeInit() async throws {
    let s = Size(width: 40, height: 30)
    #expect(s.width == 40)
    #expect(s.height == 30)
}

@Test func testConstraintPixels() async throws {
    let constraint = Constraint.pixels(10)
    #expect(constraint.resolve(in: 20) == 10)
    // .pixels returns the fixed value, capped at available space
    #expect(constraint.resolve(in: 5) == 5)
}

@Test func testConstraintPercentage() async throws {
    let constraint = Constraint.percentage(50)
    #expect(constraint.resolve(in: 100) == 50)
    #expect(constraint.resolve(in: 60) == 30) // Int truncation
}

@Test func testModifierAnsiPrefix() async throws {
    #expect(Modifier.bold.ansiPrefix == 1)
    #expect(Modifier.dim.ansiPrefix == 2)
    #expect(Modifier.underline.ansiPrefix == 4)
    #expect(Modifier.reverse.ansiPrefix == 7)
}

@Test func testColorAnsiCode() async throws {
    #expect(Color.red.ansiCode == 1)
    #expect(Color.green.ansiCode == 2)
    #expect(Color.blue.ansiCode == 4)
    #expect(Color.white.ansiCode == 7)
}

@Test func testStyleDefault() async throws {
    let style = Style()
    #expect(style.foreground == nil)
    #expect(style.background == nil)
    #expect(style.modifier == .none)
}

@Test func testStyleWithForeground() async throws {
    let style = Style(foreground: .red)
    #expect(style.foreground == .red)
    #expect(style.background == nil)
    #expect(style.modifier == .none)
}

@Test func testStyleWithBackground() async throws {
    let style = Style(background: .blue)
    #expect(style.foreground == nil)
    #expect(style.background == .blue)
    #expect(style.modifier == .none)
}

@Test func testStyleWithModifier() async throws {
    let style = Style(modifier: .bold)
    #expect(style.modifier == .bold)
}

@Test func testParagraphRender() async throws {
    let paragraph = Paragraph("Hello World", style: Style(foreground: .red, modifier: .bold), alignment: .center)
    let rect = Rect(x: 0, y: 0, width: 15, height: 5)
    let result = paragraph.render(in: rect)
    #expect(result.contains("Hello World"))
    #expect(result.contains("\u{001B}[1m")) // ANSI bold
    #expect(result.contains("\u{001B}[31m")) // ANSI red color
    #expect(result.contains("\u{001B}[0m")) // ANSI reset
}

@Test func testParagraphCenterAlignment() async throws {
    let paragraph = Paragraph("Hello", alignment: .center)
    let rect = Rect(x: 0, y: 0, width: 20, height: 3)
    let result = paragraph.render(in: rect)
    #expect(result.contains("Hello"))
}

@Test func testButtonRender() async throws {
    let style = Style(foreground: .blue, modifier: .bold)
    let button = Button("Click Me", style: style)
    let rect = Rect(x: 0, y: 0, width: 15, height: 3)
    let result = button.render(in: rect)
    #expect(result.contains("Click Me"))
    #expect(result.contains("\u{001B}[34m")) // ANSI blue
    #expect(result.contains("\u{001B}[1m")) // ANSI bold
    #expect(result.contains("\u{001B}[0m")) // ANSI reset
}

@Test func testListRender() async throws {
    let list = List(["Item 1", "Item 2", "Item 3"], selectedIndex: 1)
    let rect = Rect(x: 0, y: 0, width: 20, height: 5)
    let result = list.render(in: rect)
    #expect(result.contains("▸ Item 2")) // selected item has prefix
    #expect(result.contains("\u{001B}[34m")) // blue foreground for selected
}

@Test func testBlockRender() async throws {
    let paragraph = Paragraph("Hello World")
    let block = Block(paragraph, title: "Title", titleAlignment: .center)
    let rect = Rect(x: 0, y: 0, width: 20, height: 10)
    let result = block.render(in: rect)
    #expect(result.contains("+"))
    #expect(result.contains("-"))
    #expect(result.contains("|"))
    #expect(result.contains("Title"))
}

@Test func testKeyEnum() async throws {
    #expect(Key.up == Key.up)
    #expect(Key.down == Key.down)
    #expect(Key.char("a") == Key.char("a"))
    #expect(Key.char("a").character == "a")
    #expect(Key.esc == Key.esc)
}

@Test func testEventEnum() async throws {
    #expect(Event.key(.up) == Event.key(.up))
    #expect(Event.resize(80, 24) == Event.resize(80, 24))
}

@Test func testAlignmentOffset() async throws {
    let alignment = Alignment.center
    #expect(alignment.offset(in: 10, total: 5) == 2) // (10-5)/2 = 2
    #expect(Alignment.start.offset(in: 10, total: 5) == 0)
    #expect(Alignment.end.offset(in: 10, total: 5) == 5)
}
