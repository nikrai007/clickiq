import AppKit
import Mascot
import SwiftUI

/// Menu-bar icon: template outline, with an iris dot during tasks or microphone capture.
public enum MenuBarIcon {
    public static func image(running: Bool) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let img = NSImage(size: size, flipped: true) { _ in
            let path = HandShape().path(in: CGRect(x: 2, y: 2, width: 14, height: 14))
            let p = NSBezierPath(cgPath: path.cgPath)
            p.lineWidth = 1.4
            NSColor.black.setStroke()
            p.stroke()
            if running {
                NSColor(srgbRed: 0.56, green: 0.34, blue: 0.84, alpha: 1).setFill()
                NSBezierPath(ovalIn: NSRect(x: 13, y: 13, width: 4, height: 4)).fill()
            }
            return true
        }
        img.isTemplate = !running
        return img
    }
}
