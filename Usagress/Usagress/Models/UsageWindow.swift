import Foundation

struct UsageWindow: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    /// Percent used in range 0...100.
    let percentUsed: Double
    let resetsAt: Date?

    var percentRemaining: Double {
        max(0, 100 - percentUsed)
    }

    var isAvailable: Bool {
        percentUsed.isFinite
    }
}

struct ClaudeUsageSnapshot: Equatable, Sendable {
    let session: UsageWindow?
    let weekly: UsageWindow?
    let fetchedAt: Date
    let source: CredentialSource

    var windows: [UsageWindow] {
        [session, weekly].compactMap { $0 }
    }

    /// Window shown in the closed menu-bar item (highest usage first).
    var primaryWindow: UsageWindow? {
        windows.max(by: { $0.percentUsed < $1.percentUsed })
    }
}

enum CredentialSource: String, Equatable, Sendable {
    case manual
    case credentialsFile
    case claudeCodeKeychain
}

enum UsagressError: LocalizedError, Equatable {
    case missingCredential
    case invalidCredential
    case httpStatus(Int)
    case decodingFailed
    case network(String)

    var errorDescription: String? {
        switch self {
        case .missingCredential:
            return "No Claude credential found. Sign in with Claude Code or paste a token in Settings."
        case .invalidCredential:
            return "Claude credential is invalid or expired."
        case .httpStatus(let code):
            return "Claude usage request failed (HTTP \(code))."
        case .decodingFailed:
            return "Could not parse Claude usage response."
        case .network(let message):
            return message
        }
    }
}
