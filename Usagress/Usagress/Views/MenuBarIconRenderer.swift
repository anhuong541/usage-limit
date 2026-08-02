import AppKit
import SwiftUI

enum MenuBarIconRenderer {
    static func progressImage(percentUsed: Double, width: CGFloat = 52, height: CGFloat = 12) -> NSImage {
        let clamped = min(max(percentUsed, 0), 100)
        let size = NSSize(width: width, height: height)

        return NSImage(size: size, flipped: false) { _ in
            let trackRect = NSRect(x: 0.5, y: 2, width: width - 1, height: height - 4)
            let track = NSBezierPath(roundedRect: trackRect, xRadius: 3, yRadius: 3)
            NSColor.labelColor.withAlphaComponent(0.18).setFill()
            track.fill()

            let fillWidth = max((width - 1) * clamped / 100, clamped > 0 ? 4 : 0)
            if fillWidth > 0 {
                let fillRect = NSRect(x: 0.5, y: 2, width: fillWidth, height: height - 4)
                let fill = NSBezierPath(roundedRect: fillRect, xRadius: 3, yRadius: 3)
                fillColor(for: clamped).setFill()
                fill.fill()
            }
            return true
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
