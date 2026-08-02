import SwiftUI

struct SettingsView: View {
    @Bindable var store: UsageStore
    @State private var tokenDraft = ""
    @State private var statusMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Claude credential")
                .font(.system(size: 13, weight: .semibold))

            Text("Usagress auto-reads Claude Code Keychain or ~/.claude/.credentials.json. You can also paste an OAuth / setup token.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            SecureField("Paste sk-ant-oat… or access token", text: $tokenDraft)
                .textFieldStyle(.roundedBorder)

            HStack {
                Button("Save token") {
                    saveToken()
                }
                .disabled(tokenDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Button("Clear saved token") {
                    store.clearManualToken()
                    tokenDraft = ""
                    statusMessage = "Saved token cleared. Auto-detect will be used."
                    Task { await store.refresh() }
                }
                .disabled(!ClaudeCredentialProvider.hasManualToken())
            }

            Toggle("Prefer saved token over auto-detect", isOn: $store.preferManualToken)
                .onChange(of: store.preferManualToken) { _, _ in
                    Task { await store.refresh() }
                }

            if let statusMessage {
                Text(statusMessage)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func saveToken() {
        do {
            try store.saveManualToken(tokenDraft)
            tokenDraft = ""
            statusMessage = "Token saved to Keychain."
            Task { await store.refresh() }
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
