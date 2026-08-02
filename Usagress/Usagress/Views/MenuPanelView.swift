import AppKit
import SwiftUI

struct MenuPanelView: View {
    @Bindable var store: UsageStore
    @State private var showSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Claude")
                    .font(.system(size: 15, weight: .bold))
                Spacer()
                if store.isLoading {
                    ProgressView()
                        .controlSize(.small)
                }
            }

            if let snapshot = store.snapshot, !snapshot.windows.isEmpty {
                ForEach(snapshot.windows) { window in
                    UsageRowView(window: window)
                }

                Text("Updated \(snapshot.fetchedAt, style: .relative) · \(sourceLabel(snapshot.source))")
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
            } else if let error = store.lastError {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text("Waiting for Claude usage…")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            Divider()

            if showSettings {
                SettingsView(store: store)
                Divider()
            }

            HStack {
                Button(showSettings ? "Hide Settings" : "Settings") {
                    showSettings.toggle()
                }
                .buttonStyle(.plain)

                Spacer()

                Button("Refresh") {
                    Task { await store.refresh() }
                }
                .buttonStyle(.plain)
                .disabled(store.isLoading)

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
            }
            .font(.system(size: 12, weight: .medium))
        }
        .padding(14)
        .frame(width: 280)
    }

    private func sourceLabel(_ source: CredentialSource) -> String {
        switch source {
        case .manual:
            return "manual token"
        case .credentialsFile:
            return "credentials file"
        case .claudeCodeKeychain:
            return "Claude Code Keychain"
        }
    }
}
