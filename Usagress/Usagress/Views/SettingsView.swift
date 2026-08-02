import SwiftUI

@MainActor
struct SettingsView: View {
    @Bindable var store: UsageStore
    @State private var tokenDraft = ""
    @State private var codexTokenDraft = ""
    @State private var codexAccountIdDraft = ""
    @State private var statusMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                menuBarPreferenceCard

                credentialCard(provider: .claude) {
                    claudeFields
                }

                credentialCard(provider: .codex) {
                    codexFields
                }

                if let statusMessage {
                    Text(statusMessage)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxHeight: 420)
    }

    private var menuBarPreferenceCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Menu bar display")
                .font(.system(size: 13, weight: .semibold))

            Text(store.menuBarPreference.subtitle)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Picker("Priority", selection: $store.menuBarPreference) {
                ForEach(MenuBarPreference.allCases) { preference in
                    Text(preference.title).tag(preference)
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)

            Text("If the chosen window has no data, Usagress falls back automatically.")
                .font(.system(size: 10))
                .foregroundStyle(.tertiary)
        }
        .padding(10)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: AppConstants.Panel.cornerRadius, style: .continuous))
    }

    private var claudeFields: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Auto-reads Claude Code Keychain or ~/.claude/.credentials.json.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            SecureField("Paste sk-ant-oat… or access token", text: $tokenDraft)
                .textFieldStyle(.roundedBorder)

            HStack {
                Button("Save token") {
                    saveClaudeToken()
                }
                .disabled(tokenDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Button("Clear") {
                    store.clearManualToken()
                    tokenDraft = ""
                    statusMessage = "Claude saved token cleared."
                    Task { await store.refresh() }
                }
                .disabled(!ClaudeCredentialProvider.hasManualToken())
            }

            Toggle("Prefer saved Claude token", isOn: $store.preferManualToken)
                .onChange(of: store.preferManualToken) { _, _ in
                    Task { await store.refresh() }
                }
        }
    }

    private var codexFields: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Auto-reads ~/.codex/auth.json from Codex CLI login.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            SecureField("Paste Codex access token", text: $codexTokenDraft)
                .textFieldStyle(.roundedBorder)

            TextField("Account id (optional)", text: $codexAccountIdDraft)
                .textFieldStyle(.roundedBorder)

            HStack {
                Button("Save token") {
                    saveCodexToken()
                }
                .disabled(codexTokenDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                Button("Clear") {
                    store.clearCodexManualToken()
                    codexTokenDraft = ""
                    codexAccountIdDraft = ""
                    statusMessage = "Codex saved token cleared."
                    Task { await store.refresh() }
                }
                .disabled(!CodexCredentialProvider.hasManualToken())
            }

            Toggle("Prefer saved Codex token", isOn: $store.preferCodexManualToken)
                .onChange(of: store.preferCodexManualToken) { _, _ in
                    Task { await store.refresh() }
                }
        }
    }

    private func credentialCard<Content: View>(
        provider: UsageProvider,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(provider.accent)
                    .frame(width: AppConstants.Panel.accentBarWidth, height: 14)

                Text("\(provider.title) credential")
                    .font(.system(size: 13, weight: .semibold))
            }

            content()
        }
        .padding(10)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: AppConstants.Panel.cornerRadius, style: .continuous))
    }

    private func saveClaudeToken() {
        do {
            try store.saveManualToken(tokenDraft)
            tokenDraft = ""
            statusMessage = "Claude token saved to Keychain."
            Task { await store.refresh() }
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    private func saveCodexToken() {
        do {
            try store.saveCodexManualToken(codexTokenDraft, accountId: codexAccountIdDraft)
            codexTokenDraft = ""
            statusMessage = "Codex token saved to Keychain."
            Task { await store.refresh() }
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
