import Foundation

// "Stop monitoring these episodes" beyond the files being deleted (web
// `manage-files/cross-version.ts`, 0.4.240). The episode monitor flag is shared
// by every version of a title, so on a title with more than one monitored
// version, unmonitoring after clearing the HD files also stops the 4K searching.

/// What the clear-out's toggle says and where it starts.
public struct ManageMonitorImpact: Sendable, Equatable {
    /// The title has more than one monitored version: "… in every version".
    public let multiVersion: Bool
    /// The monitored versions not being cleared (they stop searching too), in tier order.
    public let otherVersionIds: [Int]
    /// The toggle's default: always off, so a clean-up leaves the episodes
    /// Wanted and searched for (held-review spec §3.6b, owner 2026-12-16;
    /// the web does the same). Turning it on is the owner's choice.
    public let defaultStop: Bool

    public init(multiVersion: Bool, otherVersionIds: [Int], defaultStop: Bool = false) {
        self.multiVersion = multiVersion
        self.otherVersionIds = otherVersionIds
        self.defaultStop = defaultStop
    }

    public static let single = ManageMonitorImpact(multiVersion: false, otherVersionIds: [])
}

extension ManageEpisodes {
    /// The title's monitored versions beyond the ones being cleared: with
    /// more than one, unmonitoring also stops them searching.
    public static func monitorImpact(detail: ItemDetail, allRows: [ManagedFileRow],
                                     deleting: [ManagedFileItem]) -> ManageMonitorImpact {
        let monitored = detail.orderedEditions.filter(\.monitored)
        guard monitored.count > 1 else { return .single }
        let clearing = Set(deleting.map(\.row.versionId))
        let others = monitored.filter { !clearing.contains($0.id) }.map(\.id)
        return ManageMonitorImpact(multiVersion: true, otherVersionIds: others)
    }

    /// The sheet's rows with the episodes the server just unmonitored drawn
    /// unmonitored (the title's detail is a snapshot from when it opened).
    public static func unmonitoring(_ items: [ManagedFileItem], episodeIds: Set<Int>,
                                    detail: ItemDetail) -> [ManagedFileItem] {
        guard !episodeIds.isEmpty else { return items }
        let lookup = Lookup(detail)
        return items.map { item in
            guard item.monitored, let s = item.row.season else { return item }
            let hit = item.row.episodes.contains { lookup.episodes["\(s):\($0)"].map { episodeIds.contains($0.id) } ?? false }
            return hit ? ManagedFileItem(row: item.row, monitored: false) : item
        }
    }

}
