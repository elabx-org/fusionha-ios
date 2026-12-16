import Foundation

// Hand-written models for the endpoints the app uses so far. Field names follow
// `openapi.json` (decoded with `.convertFromSnakeCase`); nullable fields are optional.
// These move to Swift OpenAPI Generator output once the spec is trimmed to what we use.

public enum QualityTier: String, Codable, Sendable, Hashable {
    case hd = "HD-1080p"
    case uhd = "UHD-2160p"

    /// Chip label, matching the web's `HD·1080p` / `UHD·4K`.
    public var chipLabel: String {
        switch self {
        case .hd: return "HD·1080p"
        case .uhd: return "UHD·4K"
        }
    }

    public var shortLabel: String { self == .hd ? "1080p" : "4K" }
}

public enum MediaKind: String, Codable, Sendable {
    case movie
    case series
}

/// The web's status vocabulary (`frontend/src/lib/status.ts`). The library and
/// calendar endpoints send `done` / `grabbing` / `wanted` / `upgrading`; the other
/// arr states are accepted too. Unknown values decode to `.other` so a newer server
/// never breaks an older app.
public enum EditionStatus: Decodable, Sendable, Hashable {
    case downloaded, downloading, upgrading, missing, unaired, upcoming
    case unmonitored, onair, premiere, stuck, deadlink, available
    case other(String)

    public init(rawValue: String) {
        switch rawValue {
        case "done", "downloaded": self = .downloaded
        case "grabbing", "downloading": self = .downloading
        case "upgrading": self = .upgrading
        case "missing", "wanted": self = .missing
        case "unaired": self = .unaired
        case "upcoming": self = .upcoming
        case "unmonitored": self = .unmonitored
        case "onair": self = .onair
        case "premiere": self = .premiere
        case "stuck": self = .stuck
        case "deadlink": self = .deadlink
        case "available": self = .available
        default: self = .other(rawValue)
        }
    }

    public init(from decoder: Decoder) throws {
        self.init(rawValue: try decoder.singleValueContainer().decode(String.self))
    }

    public var label: String {
        switch self {
        case .downloaded: return "Downloaded"
        case .downloading: return "Downloading"
        case .upgrading: return "Upgrading"
        case .missing: return "Missing"
        case .unaired: return "Unaired"
        case .upcoming: return "Upcoming"
        case .unmonitored: return "Unmonitored"
        case .onair: return "On Air"
        case .premiere: return "Premiere"
        case .stuck: return "Stuck"
        case .deadlink: return "Dead link"
        case .available: return "Available"
        case .other(let raw): return raw.capitalized
        }
    }
}

// MARK: - Auth

public struct LoginRequest: Encodable, Sendable {
    public let username: String
    public let password: String
}

public struct TokenCreate: Encodable, Sendable {
    public let name: String
}

public struct TokenMint: Decodable, Sendable {
    public let id: Int
    public let name: String
    public let tokenPrefix: String
    public let token: String
}

/// `GET /api/v1/setup-status` (unauthenticated): which sign-in methods the server offers.
public struct SetupStatus: Decodable, Sendable {
    public let needsSetup: Bool
    public let plexSsoEnabled: Bool?
    public let localLoginEnabled: Bool?
    // The admin's login-page appearance (Settings → General → Login page).
    public let loginLayout: String?
    public let loginBackground: String?
    public let loginShowLogo: Bool?
    public let loginShowWordmark: Bool?
    public let loginShowTagline: Bool?
    /// The Living logo layout's "Media morphs" toggle (0.4.128+).
    public let loginLivingMedia: Bool?
    /// "Explore the demo" on the login page (and whether it asks for credentials).
    public let demoMode: Bool?
    public let demoRequireCredentials: Bool?

    public var offersPlex: Bool { plexSsoEnabled == true }
    /// Older servers don't send the flag; username/password was always available there.
    public var offersPassword: Bool { localLoginEnabled ?? true }
}

/// `POST /api/v1/auth/plex/pin`. Note `authUrl` is camelCase on the wire.
public struct PlexPin: Decodable, Sendable {
    public let id: Int
    public let code: String
    public let authUrl: String
}

public enum PlexPinState: Sendable {
    case pending
    case signedIn
}

// HealthResponse: ServerHealthModels.swift.

// MARK: - Queue  (GET /api/v1/queue)

public struct QueuePage: Decodable, Sendable {
    public let items: [QueueItem]
    public let total: Int
    public let justFinished: [QueueItem]?
    /// The idle "Pipeline idle · Last import …" line (0.4.189; page 1 only).
    public let pipeline: QueuePipeline?
    /// fusionha's own downloads are paused (0.4.205).
    public var paused: Bool? = nil
    public var pausedAt: String? = nil
}

public struct QueueItem: Decodable, Sendable, Identifiable, Hashable {
    public let id: Int
    public let title: String
    public let episodeLabel: String?
    public let releaseTitle: String?
    public let status: String
    public let size: Double
    public let sizeleft: Double
    /// Percent, 0–100.
    public let progress: Double
    public let stalled: Bool
    public let needsAttention: Bool?
    public let mediaItemId: Int
    public let editionId: Int
    public let tier: QualityTier
    public let posterUrl: String?
    public let phase: String?
    public let step: String?
    public let phasePercent: Int?
    // Extra queue fields the Activity screen reads (all optional, so older
    // servers and the widgets keep decoding).
    public let `protocol`: String?
    public let downloadClient: String?
    public let indexer: String?
    public let grabTrigger: String?
    public let heldReason: String?
    public let heldDetail: HeldDetail?
    /// HELD rows (0.4.203+): the server's shared display copy, the same words
    /// the web card, the history and the app render.
    public var held: HeldDisplay? = nil
    /// The decision-card vocabulary for the same hold (held-review plan,
    /// e.g. `would_orphan`, `tier_mismatch`); read it first, else `held`.
    public var heldCause: HeldDisplay? = nil
    /// The hold's cause: `held_cause` when the server sends it, else `held`.
    public var cause: HeldDisplay? { heldCause ?? held }
    public let warning: String?
    public let nextStep: String?
    public let hasDownloadedFile: Bool?
    public let grabbedAt: String?
    public let ageSeconds: Double?
    public let episodeId: Int?
    public let phaseTerminal: Bool?
    public let outcome: String?
    public let terminalReason: String?
    public let finishedAt: String?
    // Queue card (0.4.189, `QueueCardModels.swift`): the furthest decypharr
    // stage reached, the server's stage plan, a pack's file count and
    // done/current/waiting ranges, the grab behind it (for Re-grab), and the
    // release facts parsed from its name.
    public let lastPhase: String?
    public let stages: QueueStages?
    public let fileCount: Int?
    public let packRanges: QueuePackRanges?
    /// A held pack's per-file decisions (0.4.196, `QueuePackDecisions.swift`).
    public let packSummary: QueuePackSummary?
    public let packMixed: QueuePackMixed?
    public let packOutcomeRanges: [QueuePackOutcomeRange]?
    public let grabHistoryId: Int?
    public let parsed: ReleaseFacts?
    /// What ffprobe measured on a held download (the card's probed chips).
    public let probe: ManualImportProbe?
    /// The version's cut ("Extended", "Black & White"); nil for Standard (0.4.192).
    public let edition: String?
    /// The title tracks more than one edition, so Standard is named too.
    public let hasMultipleEditions: Bool?
    /// The download client's time left (0.4.216); nil when it doesn't know.
    public let etaSeconds: Int?

    public var fraction: Double { doneFraction }
}

// MARK: - Library  (GET /api/v1/library)

public struct MediaItem: Decodable, Sendable, Identifiable, Hashable {
    public let id: Int
    public let title: String
    public let kind: MediaKind
    public let year: Int?
    public let isAnime: Bool?
    public let posterUrl: String?
    public let backdropUrl: String?
    public let monitored: Bool?
    public let hasAttention: Bool?
    public let releaseDate: String?
    public let addedAt: String?
    public let editions: [Edition]
    // Read by the Library's kind buckets, upcoming state and list view.
    public let isAnimation: Bool?
    public let isAvailable: Bool?
    public let nextRelease: String?
    public let tmdbId: Int?
    public let tvdbId: Int?
    public let imdbId: String?
    public let seriesType: String?
    public let metadataProvider: String?
    /// The first stored network (series) or production company (movies)
    /// with a logo: an absolute TMDB PNG with alpha (0.4.238).
    public let networkName: String?
    public let networkLogoUrl: String?

    /// The row's network mark (0.4.238), or nil when it has none.
    public var networkMark: Studio? {
        guard let networkLogoUrl else { return nil }
        return Studio(name: networkName ?? "", logoUrl: networkLogoUrl)
    }
}

public struct Edition: Decodable, Sendable, Identifiable, Hashable {
    public let id: Int
    public let tier: QualityTier
    public let movieEdition: String?
    public let monitored: Bool
    public let status: EditionStatus
    public let have: Int?
    public let total: Int?
    public let size: Double?
    public let attention: Bool?
    public let unresolvedFileCount: Int?
    public let deadLinkCount: Int?
    public let availableFrom: String?
    public let monitor: String?
    public let rootFolderId: Int?
    public let qualityProfileId: Int?
    /// `theatrical` / `digital` / `physical`: which release `availableFrom` belongs to.
    public let availableStage: String?
    /// The date is the backend's +45d/+90d estimate rather than a typed TMDB date.
    public let availableEstimated: Bool?
    public let grabbable: Bool?
}

// MARK: - Wanted  (GET /api/v1/wanted)

public struct WantedCounts: Decodable, Sendable {
    public let total: Int
    public let missingCount: Int?
    public let cutoffUnmetCount: Int?
    public let upcomingCount: Int?
}

// MARK: - Calendar  (GET /api/v1/calendar)

public struct CalendarEntry: Decodable, Sendable, Hashable {
    public let type: String
    public let date: String
    public let itemId: Int
    public let title: String
    public let mediaKind: MediaKind
    public let isAnime: Bool
    public let posterUrl: String?
    public let seasonNumber: Int?
    public let episodeNumber: Int?
    public let absoluteNumber: Int?
    public let episodeTitle: String?
    public let editions: [CalendarEdition]
    /// `theatrical` / `digital` / `physical` for movie releases.
    public let releaseType: String?
    /// The precise air instant (UTC) when known; places the entry on its local day.
    public let airDatetime: String?
    /// Minutes; makes the air window `9:00 PM – 9:50 PM`.
    public let runtime: Int?
    public let backdropUrl: String?
}

public struct CalendarEdition: Decodable, Sendable, Hashable {
    public let editionId: Int
    public let tier: QualityTier
    public let monitored: Bool
    public let status: EditionStatus
    /// `grabbing` only (0.4.192): the download's percent, 0–100. Nil before the
    /// first poll and for decypharr phase-mode jobs (no byte percent).
    public var progress: Int? = nil
}

// MARK: - Images

public enum TMDBImage {
    /// Swap the size segment of a TMDB URL (`/w500/` → `/w185/`) for smaller surfaces.
    public static func resized(_ url: String?, to size: String) -> URL? {
        guard let url else { return nil }
        let swapped = url.replacingOccurrences(
            of: #"/t/p/[a-z0-9]+/"#, with: "/t/p/\(size)/", options: .regularExpression)
        return URL(string: swapped)
    }
}
