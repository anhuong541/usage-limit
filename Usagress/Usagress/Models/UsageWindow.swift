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

struct ProviderUsageSnapshot: Equatable, Sendable {
    let session: UsageWindow?
    let weekly: UsageWindow?
    let fetchedAt: Date
    let source: CredentialSource

    var windows: [UsageWindow] {
        [session, weekly].compactMap { $0 }
    }

    /// Window shown in the closed menu-bar item (session/hourly first, then weekly).
    var primaryWindow: UsageWindow? {
        session ?? weekly
    }
}

typealias ClaudeUsageSnapshot = ProviderUsageSnapshot
typealias CodexUsageSnapshot = ProviderUsageSnapshot

enum CredentialSource: String, Equatable, Sendable {
    case manual
    case credentialsFile
    case claudeCodeKeychain
    case codexAuthFile
}

enum UsagressError: LocalizedError, Equatable {
    case missingCredential(provider: String)
    case invalidCredential(provider: String)
    case httpStatus(provider: String, code: Int)
    case decodingFailed(provider: String)
    case network(String)

    var errorDescription: String? {
        switch self {
        case .missingCredential(let provider):
            return "No \(provider) credential found. Sign in with \(provider) or paste a token in Settings."
        case .invalidCredential(let provider):
            return "\(provider) credential is invalid or expired."
        case .httpStatus(let provider, let code):
            return "\(provider) usage request failed (HTTP \(code))."
        case .decodingFailed(let provider):
            return "Could not parse \(provider) usage response."
        case .network(let message):
            return message
        }
    }
}
