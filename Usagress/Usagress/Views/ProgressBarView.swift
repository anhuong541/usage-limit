import SwiftUI

struct ProgressBarView: View {
    let percentUsed: Double
    var height: CGFloat = 6

    private var clamped: Double {
        min(max(percentUsed, 0), 100)
    }

    private var fillColor: Color {
        UsageSeverity(percentUsed: clamped).color
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.primary.opacity(0.10))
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
    let presentation: MenuBarPresentation?

    var body: some View {
        Group {
            if let presentation {
                Image(
                    nsImage: MenuBarIconRenderer.compactLabelImage(
                        provider: presentation.provider,
                        percentUsed: presentation.window.percentUsed
                    )
                )
            } else {
                HStack(spacing: 6) {
                    Image(systemName: "chart.bar.fill")
                    Text(AppConstants.appName)
                        .font(.system(size: 12, weight: .medium))
                }
            }
        }
    }
}
