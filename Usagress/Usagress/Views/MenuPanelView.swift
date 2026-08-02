import AppKit
import SwiftUI

@MainActor
struct MenuPanelView: View {
    @Bindable var store: UsageStore
    @State private var showSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            Divider()
                .padding(.top, 10)

            Group {
                if showSettings {
                    SettingsView(store: store)
                        .padding(.top, 12)
                } else {
                    usageContent
                        .padding(.top, 12)
                }
            }

            Divider()
                .padding(.top, 12)

            footer
                .padding(.top, 10)
        }
        .padding(14)
        .frame(width: AppConstants.Panel.width)
    }

    private var header: some View {
        let isLoading = store.isLoading
        return HStack(spacing: 8) {
            if showSettings {
                Button {
                    showSettings = false
                } label: {
                    Label("Back", systemImage: "chevron.left")
                        .labelStyle(.titleAndIcon)
                        .font(.system(size: 12, weight: .medium))
                }
                .buttonStyle(.plain)

                Text("Settings")
                    .font(.system(size: 14, weight: .semibold))

                Spacer(minLength: 0)
            } else {
                Text(AppConstants.appName)
                    .font(.system(size: 14, weight: .semibold))

                Spacer(minLength: 8)

                if isLoading {
                    ProgressView()
                        .controlSize(.mini)
                }

                Button {
                    Task { await store.refresh() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12, weight: .semibold))
                }
                .buttonStyle(.plain)
                .disabled(isLoading)
                .help("Refresh usage")
            }
        }
        .foregroundStyle(.primary)
    }

    private var usageContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            providerBlock(
                provider: .claude,
                snapshot: store.snapshot,
                error: store.lastError,
                isLoading: store.isLoading
            )

            providerBlock(
                provider: .codex,
                snapshot: store.codexSnapshot,
                error: store.codexLastError,
                isLoading: store.isLoading
            )
        }
    }

    private var footer: some View {
        HStack(spacing: 14) {
            if !showSettings {
                Button {
                    showSettings = true
                } label: {
                    Label("Settings", systemImage: "gearshape")
                        .labelStyle(.titleAndIcon)
                }
                .buttonStyle(.plain)
            }

            Spacer()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .buttonStyle(.plain)
        }
        .font(.system(size: 12, weight: .medium))
        .foregroundStyle(.secondary)
    }

    @ViewBuilder
    private func providerBlock(
        provider: UsageProvider,
        snapshot: ProviderUsageSnapshot?,
        error: String?,
        isLoading: Bool
    ) -> some View {
        let peak = snapshot?.windows.map(\.percentUsed).max() ?? 0
        let severity = snapshot?.windows.isEmpty == false ? UsageSeverity(percentUsed: peak) : nil

        HStack(alignment: .top, spacing: 10) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(provider.accent)
                .frame(width: AppConstants.Panel.accentBarWidth)
                .padding(.vertical, 2)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(provider.title)
                        .font(.system(size: 13, weight: .semibold))

                    if let severity {
                        Text(severity.title)
                            .font(.system(size: 10, weight: .semibold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(severity.color.opacity(0.16), in: Capsule())
                            .foregroundStyle(severity.color)
                    }

                    Spacer(minLength: 4)
                }

                if let snapshot, !snapshot.windows.isEmpty {
                    ForEach(snapshot.windows) { window in
                        UsageRowView(window: window)
                    }

                    Text("Updated \(snapshot.fetchedAt, style: .relative) · \(sourceLabel(snapshot.source))")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                } else {
                    emptyOrErrorState(provider: provider, error: error, isLoading: isLoading)
                }
            }
        }
        .padding(10)
        .background(Color.primary.opacity(0.035), in: RoundedRectangle(cornerRadius: AppConstants.Panel.cornerRadius, style: .continuous))
    }

    @ViewBuilder
    private func emptyOrErrorState(provider: UsageProvider, error: String?, isLoading: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(shortStatus(for: error))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                Button("Open Settings") {
                    showSettings = true
                }
                .buttonStyle(.link)
                .font(.system(size: 11, weight: .medium))

                Button("Retry") {
                    Task { await store.refresh() }
                }
                .buttonStyle(.link)
                .font(.system(size: 11, weight: .medium))
                .disabled(isLoading)
            }
        }
        .accessibilityLabel("\(provider.title) unavailable")
    }

    private func shortStatus(for error: String?) -> String {
        guard let error else {
            return "No usage data yet."
        }
        if error.localizedCaseInsensitiveContains("credential") {
            return "Sign in or add a token in Settings."
        }
        if error.localizedCaseInsensitiveContains("invalid") || error.localizedCaseInsensitiveContains("expired") {
            return "Token invalid or expired."
        }
        if error.localizedCaseInsensitiveContains("HTTP") || error.localizedCaseInsensitiveContains("network") {
            return "Couldn’t refresh usage. Try again."
        }
        return error
    }

    private func sourceLabel(_ source: CredentialSource) -> String {
        switch source {
        case .manual:
            return "manual token"
        case .credentialsFile:
            return "credentials file"
        case .claudeCodeKeychain:
            return "Claude Code Keychain"
        case .codexAuthFile:
            return "Codex auth.json"
        }
    }
}
