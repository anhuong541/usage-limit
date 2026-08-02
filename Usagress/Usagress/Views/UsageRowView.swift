import SwiftUI

struct UsageRowView: View {
    let window: UsageWindow

    private var severity: UsageSeverity {
        UsageSeverity(percentUsed: window.percentUsed)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(window.title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)

                Spacer(minLength: 8)

                Text("\(Int(window.percentUsed.rounded()))%")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(severity.color)
            }

            ProgressBarView(percentUsed: window.percentUsed, height: 6)

            if let resetsAt = window.resetsAt {
                Text("Resets \(resetsAt, style: .relative)")
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}
