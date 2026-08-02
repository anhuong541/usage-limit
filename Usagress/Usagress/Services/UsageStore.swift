import Foundation
import Observation

@MainActor
@Observable
final class UsageStore {
    var snapshot: ClaudeUsageSnapshot?
    var lastError: String?
    var isLoading = false
    var preferManualToken: Bool {
        didSet { UserDefaults.standard.set(preferManualToken, forKey: AppConstants.StorageKeys.preferManualToken) }
    }

    private var pollTask: Task<Void, Never>?

    init() {
        preferManualToken = UserDefaults.standard.bool(forKey: AppConstants.StorageKeys.preferManualToken)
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

        guard let credential = ClaudeCredentialProvider.resolve(preferManual: preferManualToken) else {
            snapshot = nil
            lastError = UsagressError.missingCredential.localizedDescription
            return
        }

        do {
            let next = try await ClaudeUsageService.fetchUsage(credential: credential)
            snapshot = next
            lastError = nil
        } catch let error as UsagressError {
            lastError = error.localizedDescription
        } catch {
            lastError = error.localizedDescription
        }
    }

    func saveManualToken(_ token: String) throws {
        try ClaudeCredentialProvider.saveManualToken(token)
        preferManualToken = true
    }

    func clearManualToken() {
        ClaudeCredentialProvider.clearManualToken()
        preferManualToken = false
    }
}
