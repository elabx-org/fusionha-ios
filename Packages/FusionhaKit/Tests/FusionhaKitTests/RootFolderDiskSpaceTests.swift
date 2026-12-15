import XCTest
@testable import FusionhaKit

/// Root folders on one disk must count its space once (server 0.4.255 `volume_id`).
final class RootFolderDiskSpaceTests: XCTestCase {
    private func folders(_ json: String) throws -> [RootFolderInfo] {
        try APIClient.decoder.decode([RootFolderInfo].self, from: Data(json.utf8))
    }

    private func row(_ id: Int, _ volume: String?) -> String {
        let v = volume.map { "\"\($0)\"" } ?? "null"
        return """
        {"id": \(id), "path": "/m/\(id)", "default_import_mode": "hardlink",
         "free_space": 500, "total_space": 1000, "volume_id": \(v)}
        """
    }

    func testSharedVolumeCountsOnce() throws {
        let list = try folders("[\(row(1, "aaa")),\(row(2, "aaa")),\(row(3, "bbb"))]")
        XCTAssertEqual(list.first?.volumeId, "aaa")
        let space = RootFolderInfo.diskSpace(list)
        XCTAssertEqual(space.free, 1000)
        XCTAssertEqual(space.total, 2000)
    }

    func testNullVolumeIsItsOwnDisk() throws {
        let space = RootFolderInfo.diskSpace(try folders("[\(row(1, nil)),\(row(2, nil)),\(row(3, "aaa"))]"))
        XCTAssertEqual(space.total, 3000)
    }

    func testOlderServerWithoutFieldCountsEachFolder() throws {
        let old = #"[{"id":1,"path":"/a","default_import_mode":"hardlink","free_space":5,"total_space":10},"# +
            #"{"id":2,"path":"/b","default_import_mode":"hardlink","free_space":5,"total_space":10}]"#
        let list = try folders(old)
        XCTAssertNil(list[0].volumeId)
        XCTAssertEqual(RootFolderInfo.diskSpace(list).total, 20)
    }
}
