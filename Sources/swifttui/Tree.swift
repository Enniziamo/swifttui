// MARK: - Tree Widget

import Foundation

/// A node in a `Tree`.
public struct TreeNode: Equatable, Sendable {
    /// Node label.
    public let label: String
    /// Child nodes.
    public let children: [TreeNode]
    /// Whether this node's children are expanded.
    public let expanded: Bool

    public init(_ label: String, children: [TreeNode] = [], expanded: Bool = true) {
        self.label = label
        self.children = children
        self.expanded = expanded
    }
}

/// A hierarchical tree view widget.
///
/// Nodes are rendered with indentation and branch guides. Collapsed nodes hide
/// their children. Output is clipped to the provided rect.
public struct Tree: Widget {
    /// Root nodes.
    public let roots: [TreeNode]
    /// Style used for tree text.
    public let style: Style
    /// Indentation per depth level.
    public let indent: Int

    public init(_ roots: [TreeNode], style: Style = Style(), indent: Int = 2) {
        self.roots = roots
        self.style = style
        self.indent = Swift.max(1, indent)
    }

    public func render(in rect: Rect) -> String {
        let width = Swift.max(0, rect.width)
        let height = Swift.max(0, rect.height)
        guard width > 0, height > 0 else { return "" }

        let lines = flatten(nodes: roots, depth: 0)
        var result = ""
        for row in 0..<height {
            if row < lines.count {
                let line = fit(lines[row], width: width)
                result += StyleRenderer.apply(line, style: style) + "\n"
            } else {
                result += StyleRenderer.apply(String(repeating: " ", count: width), style: style) + "\n"
            }
        }
        return result
    }

    private func flatten(nodes: [TreeNode], depth: Int) -> [String] {
        var result: [String] = []
        for node in nodes {
            let prefix = String(repeating: " ", count: depth * indent)
            let marker: String
            if node.children.isEmpty {
                marker = "- "
            } else {
                marker = node.expanded ? "v " : "> "
            }
            result.append(prefix + marker + node.label)
            if node.expanded, !node.children.isEmpty {
                result.append(contentsOf: flatten(nodes: node.children, depth: depth + 1))
            }
        }
        return result
    }

    private func fit(_ text: String, width: Int) -> String {
        let chars = Array(text)
        if chars.count == width { return text }
        if chars.count < width {
            return text + String(repeating: " ", count: width - chars.count)
        }
        return String(chars.prefix(width))
    }
}
