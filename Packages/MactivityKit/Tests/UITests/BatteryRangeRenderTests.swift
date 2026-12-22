import AppKit
import Core
import Simulated
import SwiftUI
import Testing
@testable import UI

/// The Battery tab following the page's range (D-258), in the same suite and folder as the others.
extension NewFeaturesRenderTests {
    @Test("The Battery tab over 7 days: the whole Mac's watts and each app's (D-258)")
    func batteryRange() async throws {
        let servers = SimulatedDevServers()
        let metrics = LiveMetrics(source: SimulatedSnapshotSource(hasBattery: true), isSimulated: true)
        let apps = SimulatedHistoryStore()
        let services = AppServices(
            metrics: metrics, history: SimulatedThirtyDayHistory(apps: apps), alertLog: SimulatedAlertStateStore(),
            alertSettings: .defaults, projects: servers, terminator: servers
        )
        let source = SimulatedSnapshotSource(hasBattery: true)
        for _ in 0 ..< 3 {
            let snapshot = await source.next()
            await metrics.apply(snapshot)
            try await apps.record(snapshot)
        }
        let view = MetricDetailView(tab: .battery, services: services, range: .d7, search: "", batterySpan: .range)
        try await write(view, name: "battery-tab-7d", size: CGSize(width: 1100, height: 700))
    }

    @Test("Why is my battery draining? (D-295)")
    func batteryDrain() async throws {
        let metrics = LiveMetrics(source: SimulatedSnapshotSource(hasBattery: true), isSimulated: true)
        let source = SimulatedSnapshotSource(hasBattery: true)
        var snapshots: [Snapshot] = []
        for _ in 0 ..< 3 {
            let snapshot = await source.next()
            await metrics.apply(snapshot)
            snapshots.append(snapshot)
        }
        let servers = SimulatedDevServers()
        let services = AppServices(
            metrics: metrics, history: SimulatedThirtyDayHistory(apps: SimulatedHistoryStore()), alertLog: SimulatedAlertStateStore(),
            alertSettings: .defaults, projects: servers, terminator: servers
        )
        // The simulated Mac is a calm one: its busiest app, working hard.
        let busiest = try #require(snapshots.last?.apps.filter { $0.app.kind != .system }.max { ($0.energyMW ?? 0) < ($1.energyMW ?? 0) })
        let recent = BatteryDrain.Recent(
            draw: (0 ..< 15).map { SeriesPoint(at: Date(timeIntervalSince1970: Double($0) * 60), average: 11400, maximum: 0) },
            apps: [AppTotal(app: busiest.app, value: 3100)]
        )
        let causes = BatteryDrain.explain(snapshots, recent: recent, usualPercentPerHour: 9, lowPowerMode: false)
        #expect(causes.first?.kind == .drainRate)
        try await write(
            SlowdownSheet(services: services, model: SlowdownModel(causes: causes, topic: .battery)), name: "battery-drain",
            size: CGSize(width: 560, height: 520)
        )
        try await write(
            SlowdownSheet(services: services, model: SlowdownModel(causes: [], topic: .battery)), name: "battery-drain-plugged-in",
            size: CGSize(width: 560, height: 330)
        )
        try await write(
            MetricDetailView(tab: .battery, services: services, range: .h24, search: ""), name: "battery-tab-now",
            size: CGSize(width: 900, height: 700)
        )
    }
}
