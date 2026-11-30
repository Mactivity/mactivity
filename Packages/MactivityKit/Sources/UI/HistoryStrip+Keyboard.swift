import SwiftUI

extension HistoryStrip {
    /// The pinned bar without a pointer: ← and → step from bar to bar, starting at the latest,
    /// and Escape lets go. Top apps follows, as it does for a click (D-190).
    func movePin(_ key: KeyEquivalent, in bins: [HistoryBin]) -> KeyPress.Result {
        guard spec.topAppsMetric != nil, !bins.isEmpty else {
            return .ignored
        }
        if key == .escape {
            guard pinned != nil else {
                return .ignored
            }
            pinned = nil
            return .handled
        }
        let step = key == .rightArrow ? 1 : -1
        let current = pinnedBin.flatMap { pinned in bins.firstIndex { $0.start == pinned.start } }
        let next = current.map { $0 + step } ?? bins.count - 1
        guard bins.indices.contains(next) else {
            return .handled
        }
        pinned = bins[next]
        return .handled
    }
}
