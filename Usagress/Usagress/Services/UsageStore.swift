import Foundation
import Observation

@MainActor
@Observable
final class UsageStore {
    var snapshot: ClaudeUsageSnapshot?
    var codexSnapshot: CodexUsageSnapshot?
    var lastError: String?
    var codexLastError: String?
    var isLoading = false
    var preferManualToken: Bool {
        didSet { UserDefaults.standard.set(preferManualToken, forKey: AppConstants.StorageKeys.preferManualToken) }
    }
    var preferCodexManualToken: Bool {
        didSet { UserDefaults.standard.set(preferCodexManualToken, forKey: AppConstants.StorageKeys.preferCodexManualToken) }
    }
    var menuBarPreference: MenuBarPreference {
        didSet {
            UserDefaults.standard.set(menuBarPreference.rawValue, forKey: AppConstants.StorageKeys.menuBarPreference)
        }
    }

    /// Compact menu-bar item based on user preference, with safe fallbacks.
    var menuBarPresentation: MenuBarPresentation? {
        if let preferred = presentation(for: menuBarPreference) {
            return preferred
        }

        switch menuBarPreference {
        case .automatic:
            return nil
        case .claudeSession:
            return presentation(for: .claudeWeekly) ?? automaticPresentation()
        case .claudeWeekly:
            return presentation(for: .claudeSession) ?? automaticPresentation()
        case .codexSession:
            return presentation(for: .codexWeekly) ?? automaticPresentation()
        case .codexWeekly:
            return presentation(for: .codexSession) ?? automaticPresentation()
        }
    }

    var menuBarWindow: UsageWindow? {
        menuBarPresentation?.window
    }

    private var pollTask: Task<Void, Never>?

    init() {
        preferManualToken = UserDefaults.standard.bool(forKey: AppConstants.StorageKeys.preferManualToken)
        preferCodexManualToken = UserDefaults.standard.bool(forKey: AppConstants.StorageKeys.preferCodexManualToken)
        if let raw = UserDefaults.standard.string(forKey: AppConstants.StorageKeys.menuBarPreference),
           let saved = MenuBarPreference(rawValue: raw) {
            menuBarPreference = saved
        } else {
            menuBarPreference = .automatic
        }
        start()
    }

    func start() {
        guard pollTask == nil else { return }
        pollTask = Task { [weak self] in
            await self?.refresh()
            while let self, !Task.isCancelled {
                try? await Task.sleep(for: .seconds(AppConstants.Polling.intervalSeconds))
                await self.refresh()
            }
        }
    }

    func stop() {
        pollTask?.cancel()
        pollTask = nil
    }

    func refresh() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        async let claudeResult: Void = refreshClaude()
        async let codexResult: Void = refreshCodex()
        _ = await (claudeResult, codexResult)
    }

    func saveManualToken(_ token: String) throws {
        try ClaudeCredentialProvider.saveManualToken(token)
        preferManualToken = true
    }

    func clearManualToken() {
        ClaudeCredentialProvider.clearManualToken()
        preferManualToken = false
    }

    func saveCodexManualToken(_ token: String, accountId: String?) throws {
        try CodexCredentialProvider.saveManualToken(token, accountId: accountId)
        preferCodexManualToken = true
    }

    func clearCodexManualToken() {
        CodexCredentialProvider.clearManualToken()
        preferCodexManualToken = false
    }

    private func refreshClaude() async {
        guard let credential = ClaudeCredentialProvider.resolve(preferManual: preferManualToken) else {
            snapshot = nil
            lastError = UsagressError.missingCredential(provider: "Claude").localizedDescription
            return
        }

        do {
            snapshot = try await ClaudeUsageService.fetchUsage(credential: credential)
            lastError = nil
        } catch let error as UsagressError {
            lastError = error.localizedDescription
        } catch {
            lastError = error.localizedDescription
        }
    }

    private func refreshCodex() async {
        guard let credential = CodexCredentialProvider.resolve(preferManual: preferCodexManualToken) else {
            codexSnapshot = nil
            codexLastError = UsagressError.missingCredential(provider: "Codex").localizedDescription
            return
        }

        do {
            codexSnapshot = try await CodexUsageService.fetchUsage(credential: credential)
            codexLastError = nil
        } catch let error as UsagressError {
            codexLastError = error.localizedDescription
        } catch {
            codexLastError = error.localizedDescription
        }
    }

    private func presentation(for preference: MenuBarPreference) -> MenuBarPresentation? {
        switch preference {
        case .automatic:
            return automaticPresentation()
        case .claudeSession:
            guard let window = snapshot?.session else { return nil }
            return MenuBarPresentation(provider: .claude, window: window)
        case .claudeWeekly:
            guard let window = snapshot?.weekly else { return nil }
            return MenuBarPresentation(provider: .claude, window: window)
        case .codexSession:
            guard let window = codexSnapshot?.session else { return nil }
            return MenuBarPresentation(provider: .codex, window: window)
        case .codexWeekly:
            guard let window = codexSnapshot?.weekly else { return nil }
            return MenuBarPresentation(provider: .codex, window: window)
        }
    }

    private func automaticPresentation() -> MenuBarPresentation? {
        if let window = snapshot?.primaryWindow {
            return MenuBarPresentation(provider: .claude, window: window)
        }
        if let window = codexSnapshot?.primaryWindow {
            return MenuBarPresentation(provider: .codex, window: window)
        }
        return nil
    }
}
