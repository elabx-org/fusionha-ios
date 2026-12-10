import XCTest
@testable import FusionhaKit

/// "Allow MCP" on API tokens (fusionha MCP phase 1).
final class ApiTokenMcpTests: XCTestCase {
    private func token(_ json: String) throws -> ApiTokenInfo {
        try APIClient.decoder.decode(ApiTokenInfo.self, from: Data(json.utf8))
    }

    func testTokenCarriesMcpAllowed() throws {
        let t = try token(#"{"id": 3, "name": "Claude", "token_prefix": "fha_W", "mcp_allowed": true}"#)
        XCTAssertEqual(t.mcpAllowed, true)
    }

    func testOlderServerLeavesMcpUnknown() throws {
        let t = try token(#"{"id": 3, "name": "CI", "token_prefix": "fha_W"}"#)
        XCTAssertNil(t.mcpAllowed)
    }

    func testMcpStatusDecodes() throws {
        let s = try APIClient.decoder.decode(McpStatus.self, from: Data(#"{"mcp_enabled": false}"#.utf8))
        XCTAssertFalse(s.mcpEnabled)
    }
}
