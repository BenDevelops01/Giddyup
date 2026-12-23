import AppKit

/// Which apps make the buddy show up.
enum ShowMode: String, CaseIterable {
    case claudeOnly
    case claudeAndTerminals
    case always

    var title: String {
        switch self {
        case .claudeOnly: return "Only with the Claude app"
        case .claudeAndTerminals: return "With Claude app + terminals (Claude Code)"
        case .always: return "Always"
        }
    }
}

enum Matcher {
    /// Bundle IDs of the Claude desktop app.
    static let claudeBundleIDs: Set<String> = [
        "com.anthropic.claudefordesktop",
    ]

    /// Terminals and editors where people usually run Claude Code.
    static let terminalBundleIDs: Set<String> = [
        "com.apple.Terminal",
        "com.googlecode.iterm2",
        "dev.warp.Warp-Stable",
        "com.mitchellh.ghostty",
        "net.kovidgoyal.kitty",
        "org.alacritty",
        "io.alacritty",
        "com.github.wez.wezterm",
        "com.microsoft.VSCode",
        "com.todesktop.230313mzl4w4u92", // Cursor
        "dev.zed.Zed",
    ]

    static func isClaude(_ app: NSRunningApplication?) -> Bool {
        guard let app = app else { return false }
        if let id = app.bundleIdentifier, claudeBundleIDs.contains(id) || id.hasPrefix("com.anthropic.") {
            return true
        }
        return app.localizedName == "Claude"
    }

    static func isTerminal(_ app: NSRunningApplication?) -> Bool {
        guard let id = app?.bundleIdentifier else { return false }
        return terminalBundleIDs.contains(id)
    }

    static func shouldShow(for app: NSRunningApplication?, mode: ShowMode) -> Bool {
        switch mode {
        case .always: return true
        case .claudeOnly: return isClaude(app)
        case .claudeAndTerminals: return isClaude(app) || isTerminal(app)
        }
    }
}
