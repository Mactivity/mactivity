@testable import Core
import Foundation
import Testing

@Suite("Why is my battery draining? (D-295)")
struct BatteryDrainTests {
    private func app(_ id: String, watts: Double, kind: AppIdentity.Kind = .app) -> AppAggregate {
        AppAggregate(
            app: AppIdentity(id: id, name: id, bundleID: id, iconKey: "", kind: kind),
            processCount: 1, cpuPercent: 0, memoryBytes: 0, energyMW: watts * 1000, diskReadBPS: 0, diskWriteBPS: 0,
            netInBPS: nil, netOutBPS: nil, gpuPercent: nil
        )
    }

    private func snapshot(
        source: BatteryStats.PowerSource = .battery, percent: Double = 60, hours: Double? = 3, watts: Double? = 20, full: Double? = nil,
        apps: [AppAggregate] = [], system: [(String, Double)] = []
    ) -> Snapshot {
        let processes = system.enumerated().map { offset, process in
            ProcessSample(
                pid: Int32(100 + offset), app: "system", name: process.0, cpuPercent: process.1, footprintBytes: 0,
                diskReadBPS: 0, diskWriteBPS: 0, energyMW: nil, netInBPS: nil, netOutBPS: nil, gpuPercent: nil
            )
        }
        return Snapshot(
            at: Date(timeIntervalSince1970: 1_800_000_000), interval: .seconds(1),
            system: SystemSample(
                cpu: CPUStats(
                    totalPercent: 10, userPercent: 10, systemPercent: 0, perCorePercent: Array(repeating: 10, count: 10),
                    clusters: [], loadAverage: .zero
                ),
                memory: MemoryStats(
                    totalBytes: 16_000_000_000, usedBytes: 8_000_000_000, appBytes: 6_000_000_000, wiredBytes: 0,
                    compressedBytes: 0, cachedFilesBytes: 0, swapUsedBytes: 0, pressure: .normal, availableLevel: 50
                ),
                disk: DiskStats(volumes: [], readBPS: 0, writeBPS: 0),
                network: NetworkStats(inBPS: 0, outBPS: 0, primaryInterface: nil),
                gpu: nil,
                battery: BatteryStats(
                    percent: percent, isCharging: false, source: source, timeRemaining: hours.map { .seconds(Int($0 * 3600)) },
                    cycleCount: nil, maxCapacityPercent: nil, powerDrawWatts: watts, fullChargeWattHours: full
                ),
                sensors: nil, thermal: .nominal, uptime: .seconds(3600)
            ),
            apps: apps, processes: processes, systemPIDs: Set(processes.map(\.pid))
        )
    }

    /// `average`: the Mac's power over the last minutes; the apps' come from the snapshot's.
    private func explain(
        _ snapshot: Snapshot, average: Double? = 20, usual: Double? = nil, lowPower: Bool = false, quit: Set<String> = []
    ) -> [SlowdownCause] {
        let recent = average.flatMap { watts in
            BatteryDrain.Recent(
                draw: (0 ..< 10).map { SeriesPoint(at: Date(timeIntervalSince1970: Double($0) * 60), average: watts * 1000, maximum: 0) },
                apps: snapshot.apps.map { AppTotal(app: $0.app, value: $0.energyMW ?? 0) }
            )
        }
        let now = Snapshot(
            at: snapshot.at, interval: snapshot.interval, system: snapshot.system,
            apps: snapshot.apps.filter { !quit.contains($0.id) }, processes: snapshot.processes, systemPIDs: snapshot.systemPIDs
        )
        return BatteryDrain.explain([now], recent: recent, usualPercentPerHour: usual, lowPowerMode: lowPower)
    }

    @Test("Plugged in, or nothing sampled: nothing to explain")
    func pluggedIn() {
        #expect(explain(snapshot(source: .ac)).isEmpty)
        #expect(BatteryDrain.explain([], recent: nil, usualPercentPerHour: 10, lowPowerMode: false).isEmpty)
    }

    @Test("The rate stands out only when it's well over this Mac's usual")
    func rate() throws {
        // 60% over 3 hours is 20% an hour.
        let fast = try #require(explain(snapshot(), usual: 11).first)
        #expect(fast.kind == .drainRate)
        #expect(fast.severity == .major)
        #expect(fast.title.contains("20%") && fast.title.contains("11%"))
        #expect(explain(snapshot(), usual: 19).first?.severity == .minor)
        #expect(explain(snapshot()).first?.severity == .minor)
    }

    @Test("Before macOS has an estimate, the power is still said; with neither, no rate")
    func estimating() {
        #expect(explain(snapshot(hours: nil)).first?.kind == .drainRate)
        #expect(!explain(snapshot(hours: nil, watts: nil), average: nil).contains { $0.kind == .drainRate })
    }

    @Test("The hungriest apps come highest first, each can be quit, and small ones and macOS are left out")
    func apps() {
        let causes = explain(snapshot(apps: [
            app("Notes", watts: 0.3), app("Murmur", watts: 3), app("Chrome", watts: 5), app("macOS", watts: 6, kind: .system),
        ])).filter { $0.kind == .hungryApp }
        #expect(causes.compactMap(\.app?.id) == ["Chrome", "Murmur"])
        #expect(causes.map(\.action) == causes.compactMap(\.app).map(SlowdownCause.Action.quit))
    }

    @Test("A burst isn't the answer: the estimate is scaled to the average draw")
    func burst() throws {
        // 75 W this minute says 37 minutes left; at the 15-minute average of 15 W that's 5 times as long.
        let causes = explain(snapshot(percent: 59, hours: 37.0 / 60, watts: 75), average: 15)
        let rate = try #require(causes.first)
        #expect(rate.title.contains("19%"))
        #expect(rate.detail.contains(Formatters.duration(.seconds(185 * 60))))
    }

    @Test("The rate comes from what the battery holds, whatever macOS's estimate says")
    func capacity() throws {
        // As measured on an M5 Pro: 39% of 69 Wh at 43 W is 38 minutes, 62% an hour. Scaling macOS's
        // 2h 13m, taken at 9.4 W, said 29 minutes and 80%.
        let causes = explain(snapshot(percent: 39, hours: 133.0 / 60, watts: 9.4, full: 69), average: 43)
        #expect(try #require(causes.first).title.contains("62%"))
    }

    @Test("Without recent minutes, no app or screen is blamed, and it says why")
    func noHistory() {
        #expect(explain(snapshot(apps: [app("Simulator", watts: 45)]), average: nil).map(\.kind) == [.drainRate, .tooEarly])
        #expect(!explain(snapshot()).contains { $0.kind == .tooEarly })
        let few = [SeriesPoint(at: .now, average: 20000, maximum: 0)]
        #expect(BatteryDrain.Recent(draw: few, apps: []) == nil)
    }

    @Test("An app that has quit isn't named")
    func quitSince() {
        #expect(!explain(snapshot(apps: [app("Chrome", watts: 5)]), quit: ["Chrome"]).contains { $0.kind == .hungryApp })
    }

    @Test("The screen isn't blamed for more than a screen can use")
    func beyondScreen() throws {
        let small = try #require(explain(snapshot(), average: 8).first { $0.kind == .restOfMac })
        let large = try #require(explain(snapshot(), average: 40).first { $0.kind == .restOfMac })
        #expect(small.detail != large.detail)
        #expect(!large.detail.contains("dimmer"))
    }

    @Test("Time gained: 5 W off 20 W turns 3 hours into 4, rounded down to five minutes")
    func gained() {
        #expect(BatteryDrain.timeGained(remaining: 3 * 3600, draw: 20000, without: 5000) == 3600)
        #expect(BatteryDrain.timeGained(remaining: 3 * 3600, draw: 20000, without: 1000) == 300)
        // Too little to mention, and an app that reads as the whole draw.
        #expect(BatteryDrain.timeGained(remaining: 1800, draw: 20000, without: 1000) == nil)
        #expect(BatteryDrain.timeGained(remaining: 3 * 3600, draw: 5000, without: 5000) == nil)
    }

    @Test("macOS's busy jobs are named, and what no app accounts for goes to the screen and the rest")
    func rest() {
        let kinds = explain(snapshot(apps: [app("Chrome", watts: 5)], system: [("WindowServer", 7)])).map(\.kind)
        #expect(kinds == [.drainRate, .hungryApp, .windowServer, .restOfMac, .lowPowerOff])
        #expect(!explain(snapshot(apps: [app("Chrome", watts: 5)]), average: 6).contains { $0.kind == .restOfMac })
    }

    @Test("Low Power Mode is suggested only when something stands out and it's off")
    func lowPower() {
        #expect(!explain(snapshot()).contains { $0.kind == .lowPowerOff })
        #expect(explain(snapshot(), usual: 5).contains { $0.kind == .lowPowerOff })
        #expect(!explain(snapshot(), usual: 5, lowPower: true).contains { $0.kind == .lowPowerOff })
    }

    @Test("Quick Search offers it for draining, never for the word battery, nor without a battery")
    func quickSearch() {
        func offers(_ query: String, _ snapshot: Snapshot?) -> Bool {
            QuickSearch.results(query, snapshot: snapshot, projects: []).contains(.batteryDrain)
        }
        #expect(offers("drain", snapshot()))
        #expect(offers("why is my battery", snapshot()))
        #expect(!offers("battery", snapshot()))
        #expect(!offers("drain", nil))
    }
}
