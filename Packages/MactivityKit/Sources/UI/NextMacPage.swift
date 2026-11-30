import AppKit
import Charts
import Core
import SwiftUI

/// "Your next Mac" as one US Letter page (D-181): the same view on screen and in the PDF, so
/// what you read is what you save. Light, always: it's a document.
struct NextMacPage: View {
    let report: NextMacReport

    static let size = PrintTokens.pageSize
    static let brand = [Color(red: 0.20, green: 0.52, blue: 1.00), Color(red: 0.36, green: 0.22, blue: 0.86)]

    private var advice: UpgradeAdvice {
        report.advice
    }

    func content(_ detail: NeedCard.Detail, showsDay: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: PrintTokens.Spacing.m) {
            NextMacHero(report: report)
            if let desk = advice.desk {
                NextMacDesk(desk: desk, advice: advice)
            }
            let cards = advice.needs.filter { $0.kind != .battery }
            Grid(alignment: .topLeading, horizontalSpacing: 10, verticalSpacing: 10) {
                ForEach(Array(stride(from: 0, to: cards.count, by: 2)), id: \.self) { index in
                    GridRow {
                        NeedCard(need: cards[index], detail: detail)
                        if index + 1 < cards.count {
                            NeedCard(need: cards[index + 1], detail: detail)
                        } else {
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                    }
                }
            }
            if showsDay {
                NextMacDayChart(advice: advice)
            }
            if let battery = advice.need(.battery) {
                BatteryStrip(need: battery)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: PrintTokens.Spacing.m) {
            NextMacHeader(report: report)
            if advice.needs.isEmpty {
                VStack(spacing: PrintTokens.Spacing.m) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: PrintTokens.TypeSize.display, weight: .light))
                        .foregroundStyle(LinearGradient(colors: Self.brand, startPoint: .topLeading, endPoint: .bottomTrailing))
                    Text("Not enough history yet. Mactivity records every minute; come back after a day of use.", bundle: .strings)
                        .font(.system(size: PrintTokens.TypeSize.body))
                        .foregroundStyle(NextMacStyle.muted)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: PrintTokens.Size.blurbMaxWidth)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // The fullest version that fits the page: a long language drops the evidence
                // lines first, then the meters' captions and the apps (D-181).
                ViewThatFits(in: .vertical) {
                    content(.full)
                    content(.brief)
                    content(.minimal)
                    content(.minimal, showsDay: false)
                }
            }
            Spacer(minLength: 0)
            NextMacFooter(report: report)
        }
        .padding(PrintTokens.Spacing.margin)
        .frame(width: Self.size.width, height: Self.size.height, alignment: .topLeading)
        .background(Color.white)
        .foregroundStyle(Color(white: 0.11))
        .environment(\.colorScheme, .light)
    }
}

// MARK: - Header and footer

private struct NextMacHeader: View {
    let report: NextMacReport

    var body: some View {
        HStack(alignment: .center, spacing: PrintTokens.Spacing.m) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: PrintTokens.Size.heroIcon, height: PrintTokens.Size.heroIcon)
            VStack(alignment: .leading, spacing: PrintTokens.Spacing.xxs) {
                Text("Your next Mac", bundle: .strings, comment: "Report title: what to look for in a new Mac")
                    .font(.system(size: PrintTokens.TypeSize.title, weight: .bold, design: .rounded))
                Text(subtitle)
                    .font(.system(size: PrintTokens.TypeSize.caption))
                    .foregroundStyle(Color(white: 0.45))
            }
            Spacer()
            Text((report.start ..< report.end).formatted(.interval.month(.abbreviated).day().year()))
                .font(.system(size: PrintTokens.TypeSize.caption, weight: .medium))
                .foregroundStyle(Color(white: 0.45))
        }
    }

    /// "From 30 days on this MacBook Pro · Apple M5 Pro · 36 GB · 1 TB".
    private var subtitle: String {
        let specs = [report.macName, report.chip, Formatters.memory(report.installedMemory)]
            + (report.diskCapacity > 0 ? [Formatters.bytes(report.diskCapacity)] : [])
        return String(
            localized: "From \(report.days) days on this \(specs.joined(separator: " · "))",
            bundle: .strings,
            comment: "Report subtitle: days of history, then this Mac's name, chip, memory and disk"
        )
    }
}

private struct NextMacFooter: View {
    let report: NextMacReport

    var body: some View {
        VStack(alignment: .leading, spacing: PrintTokens.Spacing.xs) {
            if report.advice.isEarly, !report.advice.needs.isEmpty {
                Text(
                    "A first look, from \(UpgradeText.hours(report.advice.hoursRecorded)) of history. It firms up after a few days of use.",
                    bundle: .strings
                )
                .font(.system(size: PrintTokens.TypeSize.fine, weight: .medium))
                .foregroundStyle(Color(red: 0.75, green: 0.42, blue: 0.0))
            }
            HStack(alignment: .firstTextBaseline) {
                Text(
                    """
                    Made by Mactivity from this Mac's own history; nothing left the Mac. \
                    What to look for, not a quote: prices and models change.
                    """,
                    bundle: .strings
                )
                Spacer(minLength: 12)
                Text(verbatim: "mactivity.app")
            }
            .font(.system(size: PrintTokens.TypeSize.tiny))
            .foregroundStyle(Color(white: 0.55))
        }
    }
}

// MARK: - The recommendation

private struct NextMacHero: View {
    let report: NextMacReport

    private var advice: UpgradeAdvice {
        report.advice
    }

    var body: some View {
        HStack(alignment: .center, spacing: PrintTokens.Spacing.xl) {
            VStack(alignment: .leading, spacing: PrintTokens.Spacing.xs) {
                Text("RECOMMENDED", bundle: .strings, comment: "Report: above the recommended Mac")
                    .font(.system(size: PrintTokens.TypeSize.fine, weight: .semibold))
                    .tracking(1.4)
                    .foregroundStyle(.white.opacity(PrintTokens.Opacity.strong))
                Text(verbatim: advice.form.name)
                    .font(.system(size: PrintTokens.TypeSize.figure, weight: .bold, design: .rounded))
                HStack(spacing: PrintTokens.Spacing.s) {
                    ForEach(specs, id: \.self) { spec in
                        Text(spec)
                            .font(.system(size: PrintTokens.TypeSize.label, weight: .semibold))
                            .padding(.horizontal, PrintTokens.Spacing.m)
                            .padding(.vertical, PrintTokens.Spacing.xs)
                            .background(.white.opacity(PrintTokens.Opacity.wash), in: .capsule)
                    }
                }
                Text(advice.formReason)
                    .font(.system(size: PrintTokens.TypeSize.caption))
                    .foregroundStyle(.white.opacity(PrintTokens.Opacity.bright))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: advice.form.symbol)
                .font(.system(size: PrintTokens.TypeSize.watermark, weight: .ultraLight))
                .foregroundStyle(.white.opacity(PrintTokens.Opacity.dim))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, PrintTokens.Spacing.xl)
        .padding(.vertical, PrintTokens.Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: NextMacPage.brand, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: .rect(cornerRadius: PrintTokens.Radius.hero)
        )
    }

    /// "Pro chip", "48 GB memory", "2 TB storage".
    private var specs: [String] {
        var specs = [advice.need(.processor).map { _ in UpgradeText.chip(advice.chip) }].compactMap(\.self)
        if advice.memoryVerdict > 0 {
            specs.append(String(localized: "\(UpgradeText.gigabytes(advice.memoryVerdict)) memory", bundle: .strings))
        }
        if advice.storageVerdict > 0 {
            specs.append(String(localized: "\(UpgradeText.storage(Double(advice.storageVerdict) / 1e12)) storage", bundle: .strings))
        }
        return specs
    }
}
