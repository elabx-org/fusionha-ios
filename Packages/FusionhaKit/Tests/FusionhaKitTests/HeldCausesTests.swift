import XCTest
@testable import FusionhaKit

/// "Needs you" by cause: one count per title per server code, largest first.
final class HeldCausesTests: XCTestCase {
    private func item(_ id: Int, title: Int, code: String?, short: String = "") throws -> QueueItem {
        var row: [String: Any] = ["id": id, "title": "T\(title)", "status": "held", "media_item_id": title,
                                  "size": 1.0, "sizeleft": 0.0, "progress": 100.0, "stalled": false, "needs_attention": false, "edition_id": 1, "version_id": 1, "tier": "HD-1080p"]
        if let code { row["held"] = ["code": code, "short": short, "text": short + "."] }
        return try APIClient.decoder.decode(QueueItem.self, from: JSONSerialization.data(withJSONObject: row))
    }

    func testCountsTitlesNotDownloads() throws {
        let orphan = (1...8).map { try? item($0, title: 70, code: "multi_episode_orphan", short: "splits an episode pair") }
        let items = try orphan.compactMap { $0 } + [
            item(9, title: 1579, code: "multi_episode_orphan", short: "splits an episode pair"),
            item(10, title: 1579, code: "multi_episode_orphan", short: "splits an episode pair"),
            item(11, title: 3817, code: "mislabeled_resolution", short: "resolution doesn't match its name"),
            item(12, title: 5, code: nil),
        ]
        let causes = HeldCauses.causes(items)
        XCTAssertEqual(causes.map(\.code), ["multi_episode_orphan", "mislabeled_resolution"])
        XCTAssertEqual(causes.map(\.titles), [2, 1])
        XCTAssertEqual(HeldCauses.line(items),
                       "Splits an episode pair: 2 · Resolution doesn't match its name: 1")
    }

    func testHeldCauseWinsOverHeld() throws {
        var row: [String: Any] = ["id": 1, "title": "T", "status": "held", "media_item_id": 1, "size": 1.0,
                                  "sizeleft": 0.0, "progress": 100.0, "stalled": false, "needs_attention": false,
                                  "edition_id": 1, "version_id": 1, "tier": "HD-1080p"]
        row["held"] = ["code": "multi_episode_orphan", "short": "splits an episode pair", "text": "x."]
        row["held_cause"] = ["code": "would_orphan", "short": "would leave E02 without a file", "text": "y."]
        let item = try APIClient.decoder.decode(QueueItem.self, from: JSONSerialization.data(withJSONObject: row))
        XCTAssertEqual(HeldCauses.causes([item]).first?.code, "would_orphan")
    }

    func testOneCauseHasNoLine() throws {
        let items = try [item(1, title: 1, code: "not_an_upgrade", short: "not an upgrade")]
        XCTAssertNil(HeldCauses.line(items))
    }
}
