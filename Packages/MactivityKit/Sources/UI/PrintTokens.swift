import SwiftUI

/// Tokens for the pages Mactivity prints: the PDF report and Your next Mac. A page is a fixed
/// US Letter sheet read on paper or in Preview, so it has its own smaller scales in points,
/// apart from the window's. Nothing on a page follows Larger figures or the window's density.
enum PrintTokens {
    /// US Letter at 72 points to the inch.
    static let pageSize = CGSize(width: 612, height: 792)

    enum TypeSize {
        static let tiny: CGFloat = 7
        static let micro: CGFloat = 8
        static let fine: CGFloat = 8.5
        static let caption: CGFloat = 9.5
        static let label: CGFloat = 10
        static let body: CGFloat = 11
        static let subhead: CGFloat = 16
        static let title: CGFloat = 20
        static let figure: CGFloat = 26
        static let display: CGFloat = 34
        static let watermark: CGFloat = 56
    }

    enum Spacing {
        static let hair: CGFloat = 1.5
        static let xxs: CGFloat = 2
        static let xs: CGFloat = 4
        static let s: CGFloat = 6
        static let m: CGFloat = 10
        static let l: CGFloat = 12
        static let xl: CGFloat = 16
        /// The page's margin.
        static let margin: CGFloat = 36
    }

    enum Radius {
        static let chip: CGFloat = 4
        static let inset: CGFloat = 8
        static let card: CGFloat = 12
        static let hero: CGFloat = 16
    }

    /// On white paper, so lighter than the window's.
    enum Opacity {
        static let ghost: Double = 0.03
        static let track: Double = 0.07
        static let wash: Double = 0.15
        static let soft: Double = 0.25
        static let dim: Double = 0.35
        static let strong: Double = 0.75
        static let bright: Double = 0.85
        static let full: Double = 0.95
    }

    enum Size {
        /// The app's icon in a page's header.
        static let headerIcon: CGFloat = 30
        static let heroIcon: CGFloat = 34
        /// A figure's box in the report's summary row.
        static let figureMinHeight: CGFloat = 52
        static let chartHeight: CGFloat = 150
        static let cardChartHeight: CGFloat = 82
        /// "1." before a ranked line.
        static let rankWidth: CGFloat = 14
        static let meterHeight: CGFloat = 8
        static let meterTick = CGSize(width: 2, height: 12)
        static let legendDot: CGFloat = 6
        static let ruleWidth: CGFloat = 1.2
        static let ruleDash: [CGFloat] = [3, 2]
        /// A line of explanation under a headline never runs the page's full width.
        static let blurbMaxWidth: CGFloat = 320
    }
}
