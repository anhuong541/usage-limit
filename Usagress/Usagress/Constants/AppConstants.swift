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

    enum Thresholds {
        static let warningPercent = 70.0
        static let criticalPercent = 90.0
    }

    enum StorageKeys {
        static let preferManualToken = "preferManualToken"
        static let showWeeklyInMenuBar = "showWeeklyInMenuBar"
        static let menuBarWindowKey = "menuBarPrimaryWindow"
    }
}
