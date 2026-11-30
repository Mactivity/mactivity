import SwiftUI

/// Layout measurements that more than one card or sheet shares, beside `Tokens.Layout`'s own.
/// A view takes its sizes from here, so a column or a placeholder is the same size wherever it
/// appears, and `make lint` refuses a raw number in a `.frame`.
extension Tokens.Layout {

    // MARK: Lines and anchors

    /// A rule drawn as a view.
    static let hairline: CGFloat = 1
    /// A timeline's spine, a marker over a ribbon.
    static let markerLine: CGFloat = 1.5
    /// An invisible point a popover is anchored to.
    static let anchor: CGFloat = 1

    // MARK: Placeholders

    /// The room a card keeps while it loads or has nothing to show, so it doesn't jump when its
    /// content arrives.
    static let placeholderSmall: CGFloat = 80
    static let placeholderMedium: CGFloat = 140
    static let placeholderLarge: CGFloat = 160
    /// A sheet's list, and the loading or empty state that stands in for it.
    static let sheetListMinHeight: CGFloat = 240
    static let sheetListTallMinHeight: CGFloat = 280
    static let sheetListExtraTallMinHeight: CGFloat = 340
    /// The gap that stands in for a summary line while a sheet loads.
    static let placeholderGap: CGFloat = 40

    // MARK: Columns

    /// A figure at the end of a row: "12.4 GB", "3h 20m".
    static let valueColumnWidth: CGFloat = 64
    static let valueColumnCompactWidth: CGFloat = 52
    /// A short label before a small chart: "CPU", "Fans".
    static let labelColumnWidth: CGFloat = 44
    static let labelColumnWideWidth: CGFloat = 140
    /// A percentage after a small meter.
    static let percentColumnMinWidth: CGFloat = 36
    /// A name that may be long: a period's title, a network's name.
    static let labelMinWidth: CGFloat = 110
    /// An app's name before a meter, wider where a second line sits under it.
    static let nameColumnWideWidth: CGFloat = 200
    static let nameColumnExtraWideWidth: CGFloat = 220
    /// A list set beside a chart never grows wider than this.
    static let sideListMaxWidth: CGFloat = 300
    /// A popover with a form or a small table in it.
    static let popoverWidth: CGFloat = 300
    /// A slider or a picker inside a settings row.
    static let controlWidth: CGFloat = 180
    static let controlWideWidth: CGFloat = 200
    static let buttonMinWidth: CGFloat = 120
    static let shortcutFieldMinWidth: CGFloat = 96

    // MARK: Small marks

    /// A meter inside a row: an accessory's charge.
    static let miniMeterWidth: CGFloat = 26
    static let miniMeterMinimumFill: CGFloat = 3
    static let inlineMeterMaxWidth: CGFloat = 160
    /// A ribbon of time: sleep, notifications by hour.
    static let ribbonHeight: CGFloat = 12
    /// One line of small labels under or beside a chart.
    static let axisLabelHeight: CGFloat = 14
    /// A legend's swatch, a heat map's cell.
    static let swatch: CGFloat = 10
    static let paletteSwatchHeight: CGFloat = 20
    /// A typeface specimen in Settings → Customize.
    static let specimenMinHeight: CGFloat = 40

    // MARK: Charts

    /// A sparkline inside a table row.
    static let rowSparklineWidth: CGFloat = 180
    static let rowSparklineHeight: CGFloat = 44
    static let miniChartHeight: CGFloat = 80
    static let smallChartHeight: CGFloat = 90
    static let chartHeight: CGFloat = 120
    static let tallChartHeight: CGFloat = 170

    // MARK: Windows and panels

    static let hudWidth: CGFloat = 480
    static let quickSearchListHeight: CGFloat = 320
    /// An app's history page: it opens at its ideal size and can be made smaller.
    static let appHistoryMinimum = CGSize(width: 640, height: 460)
    static let appHistoryIdeal = CGSize(width: 780, height: 700)
    /// Two days side by side.
    static let compareDaysMinimum = CGSize(width: 600, height: 440)
    static let compareDaysIdeal = CGSize(width: 720, height: 620)
    static let compareDaysMaximum = CGSize(width: 760, height: 680)
    /// Your next Mac: a printed page shown in a window, so it opens tall.
    static let nextMacMinimum = CGSize(width: 680, height: 460)
    static let nextMacIdeal = CGSize(width: 700, height: 760)
    static let nextMacMaximumHeight: CGFloat = 860
}

extension Tokens.Typography {
    /// Settings → Customize: the two ends of the weight slider, and the sample figure's size.
    static let specimenLight = Font.system(size: 13, weight: .light)
    static let specimenHeavy = Font.system(size: 15, weight: .heavy)
    static let specimenSize: CGFloat = 17
}

extension Tokens.IconSize {
    /// The column a row's leading glyph sits in, so the text after it lines up.
    static let glyphColumn: CGFloat = 18
    /// An app's icon in a share menu.
    static let menu: CGFloat = 22
    /// A round badge with a glyph in it.
    static let badge: CGFloat = 28
    /// The app being acted on, at the top of a sheet.
    static let sheet: CGFloat = 48
    /// The picture at the start of a banner card.
    static let banner: CGFloat = 44
}
