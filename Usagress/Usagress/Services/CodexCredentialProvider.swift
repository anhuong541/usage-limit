import Foundation

struct CodexResolvedCredential: Equatable, Sendable {
    let accessToken: String
    let accountId: String?
    let source: CredentialSource
}

enum CodexCredentialProvider {
    static func resolve(preferManual: Bool) -> CodexResolvedCredential? {
        if preferManual, let manual = readManualToken() {
            return manual
        }

        if let file = readAuthFile() {
            return file
        }

        if !preferManual, let manual = readManualToken() {
            return manual
        }

        return nil
    }

    static func saveManualToken(_ token: String, accountId: String?) throws {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw UsagressError.invalidCredential(provider: "Codex")
        }
        try KeychainStore.savePassword(
            trimmed,
            service: AppConstants.Codex.manualTokenKeychainService,
            account: AppConstants.Codex.manualTokenKeychainAccount
        )

        let trimmedAccount = accountId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if trimmedAccount.isEmpty {
            KeychainStore.deletePassword(
                service: AppConstants.Codex.manualTokenKeychainService,
                account: AppConstants.Codex.manualAccountIdKeychainAccount
            )
        } else {
            try KeychainStore.savePassword(
                trimmedAccount,
                service: AppConstants.Codex.manualTokenKeychainService,
                account: AppConstants.Codex.manualAccountIdKeychainAccount
            )
        }
    }

    static func clearManualToken() {
        KeychainStore.deletePassword(
            service: AppConstants.Codex.manualTokenKeychainService,
            account: AppConstants.Codex.manualTokenKeychainAccount
        )
        KeychainStore.deletePassword(
            service: AppConstants.Codex.manualTokenKeychainService,
            account: AppConstants.Codex.manualAccountIdKeychainAccount
        )
    }

    static func hasManualToken() -> Bool {
        readManualToken() != nil
    }

    private static func readManualToken() -> CodexResolvedCredential? {
        guard let token = KeychainStore.readPassword(
            service: AppConstants.Codex.manualTokenKeychainService,
            account: AppConstants.Codex.manualTokenKeychainAccount
        ), !token.isEmpty else {
            return nil
        }
        let accountId = KeychainStore.readPassword(
            service: AppConstants.Codex.manualTokenKeychainService,
            account: AppConstants.Codex.manualAccountIdKeychainAccount
        )
        return CodexResolvedCredential(
            accessToken: token,
            accountId: accountId?.isEmpty == false ? accountId : nil,
            source: .manual
        )
    }

    private static func readAuthFile() -> CodexResolvedCredential? {
        let path = NSString(string: AppConstants.Codex.authFilePath).expandingTildeInPath
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        let tokens = json["tokens"] as? [String: Any]
        let accessToken =
            (tokens?["access_token"] as? String)
            ?? (json["access_token"] as? String)
        guard let accessToken, !accessToken.isEmpty else {
            return nil
        }

        let accountId =
            (tokens?["account_id"] as? String)
            ?? (json["account_id"] as? String)

        return CodexResolvedCredential(
            accessToken: accessToken,
            accountId: accountId?.isEmpty == false ? accountId : nil,
            source: .codexAuthFile
        )
    }
}
