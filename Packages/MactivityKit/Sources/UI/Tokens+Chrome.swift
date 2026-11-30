import AppKit
import SwiftUI

/// Tokens for the menu bar item, motion and the sidebar's symbols, beside the shared ones.
extension Tokens {

    // MARK: Menu bar item

    /// The small displays in the menu bar (spec 4.1). Point sizes, drawn into a template image.
    public enum MenuBarItem {
        /// `NSStatusBar.system.thickness`. A taller image would be scaled down and blur.
        public static let height: CGFloat = 22
        /// The pulse glyph before a figure, graph, or stacked display.
        public static let glyph = "waveform.path.ecg"
        public static let strainGlyph = "exclamationmark.triangle.fill"
        public static let glyphSize: CGFloat = 12
        public static let glyphWeight = NSFont.Weight.semibold
        /// The glyph's slot, so swapping to the warning sign under strain keeps the width.
        public static let glyphWidth: CGFloat = 15
        /// Clear space at each end, so antialiased edges aren't clipped.
        public static let horizontalInset: CGFloat = 1
        /// Figure mode: the menu bar's own text size.
        public static let figureSize: CGFloat = 13
        public static let figureWeight = NSFont.Weight.medium
        /// Stacked mode: a tiny uppercase label centered above each value.
        public static let labelSize: CGFloat = 8.5
        public static let labelWeight = NSFont.Weight.semibold
        public static let valueSize: CGFloat = 12
        public static let valueWeight = NSFont.Weight.medium
        /// Label and value rows; together they make `height`.
        public static let labelRow: CGFloat = 8
        public static let valueRow: CGFloat = 14
        /// Template images carry alpha only; the menu bar tints them. Labels read as secondary.
        public static let labelOpacity: Double = 0.6
        /// A column with two values (network both ways): two rows of `lineRow`, in place of label
        /// and value, together `height`.
        public static let lineSize: CGFloat = 9.5
        public static let lineRow: CGFloat = 11
        public static let columnSpacing: CGFloat = 5
        /// Between the glyph and what follows.
        public static let glyphSpacing: CGFloat = 4
        /// Graph mode: one bar per recent sample, oldest on the left.
        public static let barCount = 14
        public static let barWidth: CGFloat = 2
        public static let barGap: CGFloat = 1
        public static let barHeight: CGFloat = 16
        /// An empty sample still shows a stub, so the graph's baseline stays visible.
        public static let barMinimum: CGFloat = 1
        /// Settings preview: a strip that looks like a piece of the menu bar.
        public static let previewPadding: CGFloat = 10
        public static let previewHeight: CGFloat = 24
    }

    // MARK: Motion

    /// Numbers tick; nothing else moves (spec 10.1, principle 6).
    public enum Motion {
        public static let figure = Animation.snappy(duration: 0.35)
        /// A live figure's once-a-second digit roll (`FigureText`, D-053).
        public static let tick = Animation.easeOut(duration: 0.15)

        /// `figure`, or none with Reduce Motion on: a scroll jumps rather than glides (D-221).
        public static func figure(reduced: Bool) -> Animation? {
            reduced ? nil : figure
        }
    }

    // MARK: Sidebar symbols

    public enum SidebarTint {
        public static let overview = Color.blue
        public static let checkup = Color.green
        // Metrics: also their charts' colors (D-057), in the palette from Settings → Customize
        // (D-240).
        public static var cpu: Color {
            Customization.shared.palette.color(.cpu)
        }

        public static var memory: Color {
            Customization.shared.palette.color(.memory)
        }

        public static var disk: Color {
            Customization.shared.palette.color(.disk)
        }

        public static var network: Color {
            Customization.shared.palette.color(.network)
        }

        public static var gpu: Color {
            Customization.shared.palette.color(.gpu)
        }

        public static var battery: Color {
            Customization.shared.palette.color(.battery)
        }

        public static let projects = Color.brown
        public static let agents = Color.orange
        public static let storage = Color.mint
        public static let startup = Color.cyan
        public static let security = Color.teal
        public static let volume = Color.pink
        public static let devices = Color.indigo
        public static let alerts = Color.red
        public static let history = Color.indigo
    }
}
