import Foundation

struct ResolvedCredential: Equatable, Sendable {
    let accessToken: String
    let source: CredentialSource
}

enum ClaudeCredentialProvider {
    static func resolve(preferManual: Bool) -> ResolvedCredential? {
        if preferManual, let manual = readManualToken() {
            return manual
        }

        if let file = readCredentialsFile() {
            return file
        }

        if let keychain = readClaudeCodeKeychain() {
            return keychain
        }

        if !preferManual, let manual = readManualToken() {
            return manual
        }

        return nil
    }

    static func saveManualToken(_ token: String) throws {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw UsagressError.invalidCredential(provider: "Claude")
        }
        try KeychainStore.savePassword(
            trimmed,
            service: AppConstants.Claude.manualTokenKeychainService,
            account: AppConstants.Claude.manualTokenKeychainAccount
        )
    }

    static func clearManualToken() {
        KeychainStore.deletePassword(
            service: AppConstants.Claude.manualTokenKeychainService,
            account: AppConstants.Claude.manualTokenKeychainAccount
        )
    }

    static func hasManualToken() -> Bool {
        readManualToken() != nil
    }

    private static func readManualToken() -> ResolvedCredential? {
        guard let token = KeychainStore.readPassword(
            service: AppConstants.Claude.manualTokenKeychainService,
            account: AppConstants.Claude.manualTokenKeychainAccount
        ), !token.isEmpty else {
            return nil
        }
        return ResolvedCredential(accessToken: token, source: .manual)
    }

    private static func readCredentialsFile() -> ResolvedCredential? {
        let path = NSString(string: AppConstants.Claude.credentialsFilePath).expandingTildeInPath
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let token = extractAccessToken(from: data) else {
            return nil
        }
        return ResolvedCredential(accessToken: token, source: .credentialsFile)
    }

    private static func readClaudeCodeKeychain() -> ResolvedCredential? {
        guard let raw = KeychainStore.readPassword(service: AppConstants.Claude.keychainService),
              let data = raw.data(using: .utf8),
              let token = extractAccessToken(from: data) else {
            return nil
        }
        return ResolvedCredential(accessToken: token, source: .claudeCodeKeychain)
    }

    private static func extractAccessToken(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        if let oauth = json["claudeAiOauth"] as? [String: Any],
           let token = oauth["accessToken"] as? String,
           !token.isEmpty {
            return token
        }

        if let token = json["accessToken"] as? String, !token.isEmpty {
            return token
        }

        // Some installs store the bearer token as the entire Keychain string.
        if let raw = String(data: data, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           raw.hasPrefix("sk-ant-") {
            return raw
        }

        return nil
    }
}
