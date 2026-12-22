import Foundation

/// "Why is my battery draining?" (D-295): a few seconds of snapshots on battery, read as plain
/// causes: how fast it's going beside this Mac's usual, the apps taking the most power and what
/// each costs in time, macOS's own busy jobs, and what's left for the screen. Pure, like `Slowdown`.
public enum BatteryDrain {
    /// The last minutes from History. The battery's own power figure moves about once a minute and
    /// an app's every second, so one reading of each can show an app using more than the whole Mac;
    /// averaged over the same minutes, they add up.
    public struct Recent: Sendable {
        /// The whole Mac's average power, in milliwatts.
        public let drawMW: Double
        /// Each app's average power over the same time, in milliwatts.
        public let apps: [AppTotal]

        /// Nil with too few minutes recorded, or no power in them.
        public init?(draw: [SeriesPoint], apps: [AppTotal]) {
            let readings = draw.map(\.average).filter { $0 > 0 }
            guard readings.count >= BatteryDrain.minimumMinutes else {
                return nil
            }
            drawMW = readings.reduce(0, +) / Double(readings.count)
            self.apps = apps
        }
    }

    /// How far back `Recent` looks, and the fewest minutes that say anything.
    public static let recentSpan: TimeInterval = 900
    static let minimumMinutes = 5
    /// An app is worth naming from this much power, and this share of the whole draw.
    static let hungryMilliwatts = 1000.0
    static let hungryShare = 0.1
    static let hungryLimit = 3
    /// Less time than this back isn't a reason to quit something.
    static let worthwhileGain: TimeInterval = 300
    /// What the apps don't account for, from which it's worth a line.
    static let restMilliwatts = 2000.0
    /// More than any laptop's screen draws by itself.
    static let beyondScreenMilliwatts = 15000.0

    /// - Parameters:
    ///   - snapshots: a few seconds of them, oldest first. Figures are averaged across them.
    ///   - recent: the last minutes from History; without it the rate and macOS's jobs are said, and that
    ///     it's too early for the rest.
    ///   - usualPercentPerHour: this Mac's usual drain (`Trends.drainRate`), nil with too little history.
    ///   - lowPowerMode: `ProcessInfo.isLowPowerModeEnabled`.
    /// - Returns: most important first; empty when the Mac isn't running on its battery.
    public static func explain(
        _ snapshots: [Snapshot], recent: Recent?, usualPercentPerHour: Double?, lowPowerMode: Bool
    ) -> [SlowdownCause] {
        guard let window = Slowdown.Window(snapshots), let battery = window.last.system.battery, battery.source == .battery else {
            return []
        }
        let live = (battery.systemLoadWatts ?? battery.powerDrawWatts).map { $0 * 1000 }
        let remaining = remaining(battery, live: live, average: recent?.drawMW)
        var causes = [rate(battery, draw: recent?.drawMW ?? live, remaining: remaining, usual: usualPercentPerHour)].compactMap(\.self)
        if let recent {
            causes += apps(recent, running: Set(window.last.apps.map(\.id)), remaining: remaining)
        }
        // On battery a job of macOS's that keeps a core busy costs time, however idle the rest is.
        causes += Slowdown.backgroundJobs(window).map {
            SlowdownCause(kind: $0.kind, severity: .major, title: $0.title, detail: $0.detail)
        }
        if let recent {
            causes += rest(recent)
        } else {
            causes.append(SlowdownCause(
                kind: .tooEarly, severity: .minor,
                title: String(localized: "Too early to name apps", bundle: .strings),
                detail: String(localized: "Mactivity needs about five minutes of figures first. Check again then.", bundle: .strings)
            ))
        }
        if !lowPowerMode, causes.contains(where: { $0.severity == .major }) {
            causes.append(SlowdownCause(
                kind: .lowPowerOff, severity: .minor,
                title: String(localized: "Low Power Mode is off", bundle: .strings),
                detail: String(
                    localized: "It trades some speed for a longer charge. System Settings → Battery turns it on.",
                    bundle: .strings
                )
            ))
        }
        return causes
    }

    /// Seconds left at the average draw: the charge left, in watt-hours, over that power. macOS's own
    /// estimate and the power reading update out of step, so it's only scaled from one to the other
    /// where the battery doesn't say what it holds, and used as it is without an average. Nil while
    /// macOS is still estimating.
    static func remaining(_ battery: BatteryStats, live: Double?, average: Double?) -> TimeInterval? {
        if let average, average > 0, let full = battery.fullChargeWattHours {
            return battery.percent / 100 * full / (average / 1000) * 3600
        }
        guard let estimate = battery.timeRemaining, estimate >= .seconds(60) else {
            return nil
        }
        let seconds = Double(estimate.components.seconds)
        guard let live, let average, live > 0, average > 0 else {
            return seconds
        }
        return seconds * live / average
    }

    private static func rate(_ battery: BatteryStats, draw: Double?, remaining: TimeInterval?, usual: Double?) -> SlowdownCause? {
        let power = draw.map { Formatters.power(milliwatts: $0) }
        guard let remaining else {
            return power.map {
                SlowdownCause(
                    kind: .drainRate, severity: .minor,
                    title: String(localized: "Your Mac is drawing \($0)", bundle: .strings, comment: "Battery: power, e.g. 20 W"),
                    detail: String(localized: "macOS is still working out how long the battery lasts at this rate.", bundle: .strings)
                )
            }
        }
        let now = battery.percent / (remaining / 3600)
        let fast = usual.map { Trends.drainsFaster(now: now, before: $0) } ?? false
        let nowText = Formatters.percent(now)
        let left = Formatters.duration(.seconds(remaining))
        return SlowdownCause(
            kind: .drainRate, severity: fast ? .major : .minor,
            title: usual.map {
                let usualText = Formatters.percent($0)
                return String(
                    localized: "Using \(nowText) an hour; your usual is \(usualText)", bundle: .strings,
                    comment: "Battery drain now, then this Mac's usual, e.g. Using 34% an hour; your usual is 11%"
                )
            } ?? String(localized: "Using \(nowText) of the battery an hour", bundle: .strings),
            detail: power.map {
                String(
                    localized: "Your Mac is drawing \($0). At this rate the battery lasts another \(left).", bundle: .strings,
                    comment: "Battery: power, then time left, e.g. 20 W, 1h 47m"
                )
            } ?? String(localized: "At this rate the battery lasts another \(left).", bundle: .strings)
        )
    }

    /// The apps taking the most power that are still running, each with the time quitting it would
    /// give back.
    private static func apps(_ recent: Recent, running: Set<AppIdentity.ID>, remaining: TimeInterval?) -> [SlowdownCause] {
        let draw = recent.drawMW
        return recent.apps
            .filter { $0.app.kind != .system && running.contains($0.app.id) && $0.value >= max(hungryMilliwatts, draw * hungryShare) }
            .sorted { $0.value > $1.value }
            .prefix(hungryLimit)
            .map { total in
                let app = total.app
                let powerText = Formatters.power(milliwatts: total.value)
                let gain = remaining.flatMap { timeGained(remaining: $0, draw: draw, without: total.value) }
                return SlowdownCause(
                    kind: .hungryApp, severity: .major,
                    title: String(
                        localized: "\(app.name) is using \(powerText)", bundle: .strings,
                        comment: "Battery: an app and its power, e.g. Google Chrome is using 4.2 W"
                    ),
                    detail: gain.map {
                        let gainText = Formatters.duration(.seconds($0))
                        return String(localized: "Without it, the battery would last about \(gainText) longer.", bundle: .strings)
                    } ?? String(localized: "One of the apps using the most power.", bundle: .strings),
                    app: app, action: .quit(app)
                )
            }
    }

    /// Seconds more at the lower draw, rounded down to five minutes: an estimate, not a promise.
    static func timeGained(remaining: TimeInterval, draw: Double, without power: Double) -> TimeInterval? {
        // An app's power is macOS's estimate: near the whole draw, or over it, it's too rough to count on.
        guard power > 0, power < draw * 0.9 else {
            return nil
        }
        let gain = remaining * power / (draw - power)
        return gain >= worthwhileGain ? (gain / 300).rounded(.down) * 300 : nil
    }

    private static func rest(_ recent: Recent) -> [SlowdownCause] {
        let left = recent.drawMW - recent.apps.filter { $0.app.kind != .system }.reduce(0) { $0 + $1.value }
        guard left >= restMilliwatts else {
            return []
        }
        let text = Formatters.power(milliwatts: left)
        return [SlowdownCause(
            kind: .restOfMac, severity: .minor,
            title: String(localized: "The screen, graphics and macOS use about \(text)", bundle: .strings),
            detail: left >= beyondScreenMilliwatts
                ? String(localized: "That's more than a screen needs, so graphics or macOS's own work is part of it.", bundle: .strings)
                : String(localized: "A dimmer screen is usually the quickest saving.", bundle: .strings)
        )]
    }
}
