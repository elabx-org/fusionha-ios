import Foundation

/// "Needs you" grouped by cause (held-review redesign, owner-approved
/// 2026-12-16): each hold's server code, counted once per title, largest
/// first. Uses each row's `held_cause` (else `held`) until the server's
/// `/held/summary` ships its own labels.
public enum HeldCauses {
    public struct Cause: Sendable, Equatable {
        public let code: String
        public let short: String
        public let titles: Int
    }

    public static func causes(_ items: [QueueItem]) -> [Cause] {
        var order: [String] = []
        var shorts: [String: String] = [:]
        var titles: [String: Set<Int>] = [:]
        for item in items {
            guard let held = item.cause else { continue }
            if shorts[held.code] == nil { order.append(held.code); shorts[held.code] = held.short }
            titles[held.code, default: []].insert(item.mediaItemId)
        }
        return order.map { Cause(code: $0, short: shorts[$0] ?? $0, titles: titles[$0]?.count ?? 0) }
            .enumerated()
            .sorted { ($0.element.titles, -$0.offset) > ($1.element.titles, -$1.offset) }
            .map(\.element)
    }

    /// "Splits an episode pair: 2 · Resolution doesn't match its name: 1";
    /// nil with a single cause (the rows already say it).
    public static func line(_ items: [QueueItem]) -> String? {
        let all = causes(items)
        guard all.count > 1 else { return nil }
        return all.map { "\($0.short.prefix(1).uppercased() + $0.short.dropFirst()): \($0.titles)" }
            .joined(separator: " · ")
    }
}
