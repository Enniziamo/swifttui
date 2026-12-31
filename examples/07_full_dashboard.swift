// Step 7: Putting it all together
//
// A small stateful dashboard: TerminalInput updates state, a custom Widget
// composes other widgets, and Block frames the result.

import swifttui

struct DashboardState {
    var tab = 0
    var scroll = 0
    let tabs = ["Overview", "Traffic", "Users"]
    let traffic: [Double] = [2, 4, 3, 8, 6, 9, 5, 7, 10, 6]
    let users = [
        ["Alice", "Admin"],
        ["Bob", "User"],
        ["Carol", "Editor"]
    ]

    mutating func handle(_ key: Key) {
        switch key {
        case .right, .tab: tab = min(tab + 1, tabs.count - 1)
        case .left:        tab = max(tab - 1, 0)
        case .down:        scroll = min(scroll + 10, 75)
        case .up:          scroll = max(scroll - 1, 0)
        default:           break
        }
    }
}

/// A custom widget built by composing four existing widgets into one Rect.
struct DashboardContent: Widget {
    let state: DashboardState

    func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        var result = ""
        result += Tabs(state.tabs, selectedIndex: state.tab)
            .render(in: Rect(x: 0, y: 0, width: width, height: 1))
        result += Gauge(ratio: Double(state.scroll) / 100.0, label: "Scrolled")
            .render(in: Rect(x: 0, y: 1, width: width, height: 1))
        result += Sparkline(state.traffic, maximum: 10)
            .render(in: Rect(x: 0, y: 2, width: width, height: 1))
        result += Table(headers: ["Name", "Role"], rows: state.users, showHeaderSeparator: false)
            .render(in: Rect(x: 0, y: 3, width: width, height: state.users.count + 1))
        return result
    }
}

func dashboard(_ state: DashboardState, in rect: Rect) -> String {
    let panel = Block(DashboardContent(state: state), title: "Dashboard")
    let scrollbar = Scrollbar(position: state.scroll, contentLength: 100, viewportLength: 25)
    return panel.render(in: rect)
        + scrollbar.render(in: Rect(x: 0, y: 0, width: 1, height: rect.height - 1))
}

var state = DashboardState()
let screen = Rect(x: 0, y: 0, width: 40, height: 9)

print("Initial dashboard:")
print(dashboard(state, in: screen), terminator: "")

// Simulate a user pressing Right (switch tab) and Down twice (scroll).
for key in TerminalInput.parseKeys("\u{001B}[C\u{001B}[B\u{001B}[B") {
    state.handle(key)
}
print("\nAfter Right, Down, Down:")
print(dashboard(state, in: screen), terminator: "")
