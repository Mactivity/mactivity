import Core
import Foundation
import Simulated
import Testing
@testable import UI

@MainActor
@Suite("The battery question, asked and answered (D-295)")
struct BatteryDrainSheetTests {
    @Test("Opening it samples, reads History and answers; opening the slowdown one after goes back")
    func opens() async throws {
        let servers = SimulatedDevServers()
        let metrics = LiveMetrics(source: SimulatedSnapshotSource(hasBattery: true), isSimulated: true)
        let services = AppServices(
            metrics: metrics, history: SimulatedThirtyDayHistory(apps: SimulatedHistoryStore()), alertLog: SimulatedAlertStateStore(),
            alertSettings: .defaults, projects: servers, terminator: servers
        )
        await metrics.apply(SimulatedSnapshotSource(hasBattery: true).next())
        let model = services.slowdown
        model.open(services, topic: .battery)
        #expect(model.isPresented && model.topic == .battery && model.state == .looking)
        let deadline = ContinuousClock.now + SlowdownModel.timeout + .seconds(10)
        while model.state == .looking, ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(100))
        }
        guard case let .done(causes) = model.state else {
            Issue.record("No answer: \(model.state)")
            return
        }
        #expect(causes.first?.kind == .drainRate)
        model.open(services)
        #expect(model.topic == .slow)
        model.close()
    }

    @Test("This Mac's usual comes from History, and is nil without one")
    func usual() async {
        let history = SimulatedThirtyDayHistory(apps: SimulatedHistoryStore())
        #expect(await SlowdownModel.usualDrain(history, now: Date()) != nil)
        #expect(await SlowdownModel.usualDrain(nil, now: Date()) == nil)
        #expect(await SlowdownModel.recentPower(nil, now: Date()) == nil)
    }
}
