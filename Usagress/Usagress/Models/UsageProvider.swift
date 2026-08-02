import AppKit
import SwiftUI

enum UsageProvider: String, Equatable, Sendable {
    case claude
    case codex

    var title: String {
        switch self {
        case .claude: return "Claude"
        case .codex: return "Codex"
        }
    }

    /// Short label for the compact menu-bar item.
    var compactLabel: String {
        switch self {
        case .claude: return "Claude"
        case .codex: return "Codex"
        }
    }

    var accent: Color {
        switch self {
        case .claude:
            return Color(red: 0.78, green: 0.42, blue: 0.22)
        case .codex:
            return Color(red: 0.18, green: 0.52, blue: 0.62)
        }
    }

    var accentNSColor: NSColor {
        switch self {
        case .claude:
            return NSColor(calibratedRed: 0.78, green: 0.42, blue: 0.22, alpha: 1)
        case .codex:
            return NSColor(calibratedRed: 0.18, green: 0.52, blue: 0.62, alpha: 1)
        }
    }
}

enum UsageSeverity: Equatable {
    case ok
    case warning
    case critical

    init(percentUsed: Double) {
        if percentUsed >= AppConstants.Thresholds.criticalPercent {
            self = .critical
        } else if percentUsed >= AppConstants.Thresholds.warningPercent {
            self = .warning
        } else {
            self = .ok
        }
    }

    var title: String {
        switch self {
        case .ok: return "OK"
        case .warning: return "High"
        case .critical: return "Limit"
        }
    }

    var color: Color {
        switch self {
        case .ok:
            return Color(red: 0.22, green: 0.66, blue: 0.40)
        case .warning:
            return Color(red: 0.90, green: 0.62, blue: 0.18)
        case .critical:
            return Color(red: 0.86, green: 0.28, blue: 0.24)
        }
    }
}

struct MenuBarPresentation: Equatable, Sendable {
    let provider: UsageProvider
    let window: UsageWindow
}

enum MenuBarPreference: String, CaseIterable, Identifiable, Sendable {
    case automatic
    case claudeSession
    case claudeWeekly
    case codexSession
    case codexWeekly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .automatic: return "Automatic"
        case .claudeSession: return "Claude – Session"
        case .claudeWeekly: return "Claude – Weekly"
        case .codexSession: return "Codex – Session"
        case .codexWeekly: return "Codex – Weekly"
        }
    }

    var subtitle: String {
        switch self {
        case .automatic:
            return "Claude session first, then Codex, then weekly fallbacks."
        case .claudeSession, .codexSession:
            return "Prefer the 5-hour / session window."
        case .claudeWeekly, .codexWeekly:
            return "Prefer the weekly window."
        }
    }
}
