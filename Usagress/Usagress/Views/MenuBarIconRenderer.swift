import AppKit
import SwiftUI

enum MenuBarIconRenderer {
    /// Single menu-bar image: provider + progress bar + gap + percent.
    /// Spacing is baked into pixels so MenuBarExtra cannot collapse it.
    static func compactLabelImage(provider: UsageProvider, percentUsed: Double) -> NSImage {
        let clamped = min(max(percentUsed, 0), 100)
        let barWidth = AppConstants.MenuBarCompact.progressWidth
        let barHeight = AppConstants.MenuBarCompact.progressHeight
        let gap = AppConstants.MenuBarCompact.labelSpacing
        let providerGap = AppConstants.MenuBarCompact.providerSpacing
        let providerText = provider.compactLabel
        let percentText = "\(Int(clamped.rounded()))%"

        let providerFont = NSFont.systemFont(ofSize: 11, weight: .semibold)
        let percentFont = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .semibold)

        let providerAttributes: [NSAttributedString.Key: Any] = [
            .font: providerFont,
            .foregroundColor: provider.accentNSColor,
        ]
        let percentAttributes: [NSAttributedString.Key: Any] = [
            .font: percentFont,
            .foregroundColor: NSColor.labelColor,
            .kern: 0.2,
        ]

        let providerSize = (providerText as NSString).size(withAttributes: providerAttributes)
        let percentSize = (percentText as NSString).size(withAttributes: percentAttributes)
        let totalWidth = ceil(providerSize.width) + providerGap + barWidth + gap + ceil(percentSize.width)
        let totalHeight = max(barHeight, ceil(providerSize.height), ceil(percentSize.height))
        let size = NSSize(width: totalWidth, height: totalHeight)

        let image = NSImage(size: size, flipped: false) { _ in
            let providerOrigin = NSPoint(
                x: 0,
                y: (totalHeight - providerSize.height) / 2
            )
            (providerText as NSString).draw(at: providerOrigin, withAttributes: providerAttributes)

            let barOriginX = ceil(providerSize.width) + providerGap
            drawProgressBar(
                percentUsed: clamped,
                width: barWidth,
                height: barHeight,
                xOffset: barOriginX,
                in: size
            )

            let percentOrigin = NSPoint(
                x: barOriginX + barWidth + gap,
                y: (totalHeight - percentSize.height) / 2
            )
            (percentText as NSString).draw(at: percentOrigin, withAttributes: percentAttributes)
            return true
        }
        image.isTemplate = false
        return image
    }

    static func progressImage(
        percentUsed: Double,
        width: CGFloat = AppConstants.MenuBarCompact.progressWidth,
        height: CGFloat = AppConstants.MenuBarCompact.progressHeight
    ) -> NSImage {
        let size = NSSize(width: width, height: height)
        return NSImage(size: size, flipped: false) { _ in
            drawProgressBar(percentUsed: percentUsed, width: width, height: height, xOffset: 0, in: size)
            return true
        }
    }

    private static func drawProgressBar(
        percentUsed: Double,
        width: CGFloat,
        height: CGFloat,
        xOffset: CGFloat,
        in canvasSize: NSSize
    ) {
        let clamped = min(max(percentUsed, 0), 100)
        let y = (canvasSize.height - height) / 2
        let trackRect = NSRect(x: xOffset + 0.5, y: y + 2, width: width - 1, height: height - 4)
        let track = NSBezierPath(roundedRect: trackRect, xRadius: 3, yRadius: 3)
        NSColor.labelColor.withAlphaComponent(0.18).setFill()
        track.fill()

        let fillWidth = max((width - 1) * clamped / 100, clamped > 0 ? 4 : 0)
        if fillWidth > 0 {
            let fillRect = NSRect(x: xOffset + 0.5, y: y + 2, width: fillWidth, height: height - 4)
            let fill = NSBezierPath(roundedRect: fillRect, xRadius: 3, yRadius: 3)
            fillColor(for: clamped).setFill()
            fill.fill()
        }
    }

    private static func fillColor(for percent: Double) -> NSColor {
        if percent >= AppConstants.Thresholds.criticalPercent {
            return NSColor(calibratedRed: 0.86, green: 0.28, blue: 0.24, alpha: 1)
        }
        if percent >= AppConstants.Thresholds.warningPercent {
            return NSColor(calibratedRed: 0.90, green: 0.62, blue: 0.18, alpha: 1)
        }
        return NSColor(calibratedRed: 0.22, green: 0.66, blue: 0.40, alpha: 1)
    }
}
