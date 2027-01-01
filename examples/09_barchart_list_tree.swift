// Step 9: BarChart, ListWidget, and Tree
//
// Data-oriented widgets for summaries, selectable lists, and hierarchies.

import swifttui

print("BarChart:")
let chart = BarChart([
    BarChartItem("API", value: 12, style: Style(foreground: .green)),
    BarChartItem("DB", value: 7, style: Style(foreground: .yellow)),
    BarChartItem("Cache", value: 4, style: Style(foreground: .cyan))
], maximum: 12)
print(chart.render(in: Rect(x: 0, y: 0, width: 30, height: 3)), terminator: "")

print("\nListWidget (windowed selection):")
let list = ListWidget(
    items: ["Inbox", "Starred", "Archive", "Spam", "Trash"],
    selectedIndex: 3,
    offset: 1,
    selectedStyle: Style(foreground: .black, background: .green, modifier: .bold)
)
print(list.render(in: Rect(x: 0, y: 0, width: 18, height: 3)), terminator: "")

print("Tree:")
let tree = Tree([
    TreeNode("Sources", children: [
        TreeNode("swifttui", children: [TreeNode("Table.swift"), TreeNode("Tree.swift")], expanded: true),
        TreeNode("swifttuiDemo", children: [TreeNode("main.swift")], expanded: false)
    ], expanded: true)
], style: Style(foreground: .white))
print(tree.render(in: Rect(x: 0, y: 0, width: 34, height: 5)), terminator: "")
