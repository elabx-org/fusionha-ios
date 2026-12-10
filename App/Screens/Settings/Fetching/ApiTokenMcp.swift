import SwiftUI
import FusionhaKit

// "Allow MCP" on API tokens (fusionha MCP phase 1; owner picked the row menu, 2026-12-10).
// Shown only when the server answers `GET /api/v1/tokens/mcp-status`; older servers see none of it.

enum ApiTokenMcpCopy {
    static let mintFooter = "Lets AI assistants sign in to Fusionha’s MCP server with this token. Use a separate token for each assistant so you can revoke one without the others."
    static let serverOff = "MCP is off on this server."
    static let serverOffMint = "MCP is off on this server. The token will be ready when it’s turned on."
}

/// The row's "MCP" pill: green when allowed, grey when MCP is off server-wide.
struct ApiTokenMcpPill: View {
    let serverOn: Bool

    var body: some View {
        FetchPill(text: "MCP", tone: serverOn ? .ok : .off)
            .accessibilityLabel(serverOn ? "MCP allowed" : "MCP allowed, but MCP is off on this server")
    }
}

/// The row's ⋯ menu: the "Allow MCP" switch and Revoke (Revoke still confirms).
struct ApiTokenRowMenu: View {
    let token: ApiTokenInfo
    let serverOn: Bool
    @Binding var allowed: Bool
    let onRevoke: () -> Void

    var body: some View {
        Menu {
            Section(serverOn ? "" : ApiTokenMcpCopy.serverOff) {
                Toggle("Allow MCP", systemImage: "sparkles", isOn: $allowed)
            }
            Button("Revoke", systemImage: "trash", role: .destructive, action: onRevoke)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Theme.dim)
                .frame(width: 34, height: 34)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Token options for \(token.name)")
    }
}

/// The mint sheet's "Allow MCP" switch with its footer.
struct ApiTokenMcpMintSection: View {
    @Binding var allowed: Bool
    let serverOn: Bool

    var body: some View {
        let footer = ApiTokenMcpCopy.mintFooter
        SettingsSection(footer: serverOn ? footer : "\(footer)\n\n\(ApiTokenMcpCopy.serverOffMint)") {
            Toggle(isOn: $allowed) { FieldLabel(label: "Allow MCP") }.tint(Theme.indigo)
        }
    }
}
