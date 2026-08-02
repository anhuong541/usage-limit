import SwiftUI

struct ProgressBarView: View {
    let percentUsed: Double
    var height: CGFloat = 8

    private var clamped: Double {
        min(max(percentUsed, 0), 100)
    }

    private var fillColor: Color {
        if clamped >= AppConstants.Thresholds.criticalPercent {
            return Color(red: 0.86, green: 0.28, blue: 0.24)
        }
        if clamped >= AppConstants.Thresholds.warningPercent {
            return Color(red: 0.90, green: 0.62, blue: 0.18)
        }
        return Color(red: 0.22, green: 0.66, blue: 0.40)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(0.12))
                Capsule()
                    .fill(fillColor)
                    .frame(width: max(geo.size.width * clamped / 100, clamped > 0 ? height : 0))
            }
        }
        .frame(height: height)
        .accessibilityValue(Text("\(Int(clamped.rounded())) percent used"))
    }
}

/// Compact bar drawn for the closed menu-bar item.
struct MenuBarProgressLabel: View {
    let window: UsageWindow?

    var body: some View {
        HStack(spacing: 5) {
            if let window {
                Image(nsImage: MenuBarIconRenderer.progressImage(percentUsed: window.percentUsed))
                    .resizable()
                    .frame(width: 52, height: 12)
                Text("\(Int(window.percentUsed.rounded()))%")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .monospacedDigit()
            } else {
                Image(systemName: "chart.bar.fill")
                Text(AppConstants.appName)
                    .font(.system(size: 12, weight: .medium))
            }
        }
    }
}
