import CoreGraphics
import Foundation

enum AppConstants {
    static let appName = "Usagress"
    static let bundleIdentifier = "com.anhuong541.usagress"

    enum Polling {
        static let intervalSeconds: TimeInterval = 120
        static let staleAfterSeconds: TimeInterval = 300
    }

    enum Claude {
        static let oauthUsageURL = URL(string: "https://api.anthropic.com/api/oauth/usage")!
        static let anthropicBetaHeader = "oauth-2025-04-20"
        static let userAgent = "claude-code/2.1.72"
        static let credentialsFilePath = "~/.claude/.credentials.json"
        static let keychainService = "Claude Code-credentials"
        static let manualTokenKeychainService = "com.anhuong541.usagress.claude"
        static let manualTokenKeychainAccount = "oauth-access-token"
    }

    enum Codex {
        static let usageURL = URL(string: "https://chatgpt.com/backend-api/wham/usage")!
        static let authFilePath = "~/.codex/auth.json"
        static let userAgent = "Usagress/1.0"
        static let manualTokenKeychainService = "com.anhuong541.usagress.codex"
        static let manualTokenKeychainAccount = "oauth-access-token"
        static let manualAccountIdKeychainAccount = "chatgpt-account-id"
    }

    enum Thresholds {
        static let warningPercent = 70.0
        static let criticalPercent = 90.0
    }

    enum MenuBarCompact {
        static let progressWidth: CGFloat = 68
        static let progressHeight: CGFloat = 12
        /// Gap between bar and percent; baked into the menu-bar NSImage.
        static let labelSpacing: CGFloat = 16
        static let providerSpacing: CGFloat = 6
    }

    enum Panel {
        static let width: CGFloat = 320
        static let cornerRadius: CGFloat = 10
        static let accentBarWidth: CGFloat = 3
    }

    enum StorageKeys {
        static let preferManualToken = "preferManualToken"
        static let preferCodexManualToken = "preferCodexManualToken"
        static let showWeeklyInMenuBar = "showWeeklyInMenuBar"
        static let menuBarWindowKey = "menuBarPrimaryWindow"
    }
}
