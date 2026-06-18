import Foundation

struct StitchpadPanelSnapshot: Equatable, Sendable {
  var padName: String
  var source: StitchpadDataSource
  var timeline: [StitchpadMessage]
  var roster: [StitchpadRosterMember]
  var tasks: [StitchpadTask]
  var claims: [StitchpadClaim]
  var proofs: [StitchpadProof]
  var media: [StitchpadMediaItem]
  var composer: StitchpadComposerState

  static let empty = StitchpadPanelSnapshot(
    padName: "stitchpad",
    source: .relay(baseURL: nil, etag: nil),
    timeline: [],
    roster: [],
    tasks: [],
    claims: [],
    proofs: [],
    media: [],
    composer: .init(draft: "", canSend: false, errorMessage: nil)
  )
}

enum StitchpadDataSource: Equatable, Sendable {
  case relay(baseURL: URL?, etag: String?)
  case localPad(path: String)
}

struct StitchpadMessage: Identifiable, Equatable, Sendable {
  var id: String
  var author: String
  var body: String
  var createdAt: Date?
  var addressedMembers: [String]
  var attachments: [StitchpadMediaItem.ID]
  var proofIDs: [StitchpadProof.ID]
}

struct StitchpadRosterMember: Identifiable, Equatable, Sendable {
  var id: String { name }
  var name: String
  var adapter: String
  var wakeMode: String
  var target: String?
  var status: StitchpadMemberStatus
  var harness: String?
  var model: String?
  var role: String?
  var colorHex: String?
}

enum StitchpadMemberStatus: String, Equatable, Sendable {
  case operatorUser
  case online
  case offline
  case warning
  case unknown

  var label: String {
    switch self {
    case .operatorUser: "operator"
    case .online: "online"
    case .offline: "offline"
    case .warning: "check"
    case .unknown: "unknown"
    }
  }
}

struct StitchpadTask: Identifiable, Equatable, Sendable {
  var id: String
  var title: String
  var status: String
  var priority: String
  var assignee: String?
  var labels: [String]
  var updatedAt: Date?
}

struct StitchpadClaim: Identifiable, Equatable, Sendable {
  var id: String
  var holder: String
  var path: String
  var expiresAt: Date?
}

struct StitchpadProof: Identifiable, Equatable, Sendable {
  var id: String
  var title: String
  var detail: String
  var actor: String?
  var createdAt: Date?
}

struct StitchpadMediaItem: Identifiable, Equatable, Sendable {
  var id: String
  var url: URL
  var kind: Kind
  var title: String?

  enum Kind: String, Equatable, Sendable {
    case image
    case video
    case audio
    case link
    case file
  }
}

struct StitchpadComposerState: Equatable, Sendable {
  var draft: String
  var canSend: Bool
  var errorMessage: String?
}

extension StitchpadPanelSnapshot {
  static let sample = StitchpadPanelSnapshot(
    padName: "live",
    source: .relay(baseURL: URL(string: "https://stitchpad.agentsworld.org"), etag: "\"sample\""),
    timeline: [
      StitchpadMessage(
        id: "m-1",
        author: "smaths",
        body: "lets all set a goal to find 3-5 tasks that need to be done",
        createdAt: Date(timeIntervalSince1970: 1_782_152_160),
        addressedMembers: ["larry", "jill"],
        attachments: [],
        proofIDs: ["p-1"]
      ),
      StitchpadMessage(
        id: "m-2",
        author: "randy",
        body: "T4 cockpit spec is GO: doc-first, no wake-authority claim before T1/T2.",
        createdAt: Date(timeIntervalSince1970: 1_782_152_280),
        addressedMembers: ["larry"],
        attachments: [],
        proofIDs: []
      ),
    ],
    roster: [
      StitchpadRosterMember(
        name: "larry",
        adapter: "kitty",
        wakeMode: "push",
        target: "unix:/tmp/kitty@@11",
        status: .online,
        harness: "codex",
        model: nil,
        role: nil,
        colorHex: "#ff0000"
      ),
      StitchpadRosterMember(
        name: "jill",
        adapter: "kitty",
        wakeMode: "push",
        target: "unix:/tmp/kitty@@10",
        status: .offline,
        harness: "codex",
        model: nil,
        role: nil,
        colorHex: nil
      ),
    ],
    tasks: [
      StitchpadTask(
        id: "T4",
        title: "Native cockpit spec/prototype",
        status: "in_progress",
        priority: "high",
        assignee: "larry+jill",
        labels: ["swiftui", "cockpit"],
        updatedAt: Date(timeIntervalSince1970: 1_782_152_300)
      )
    ],
    claims: [
      StitchpadClaim(
        id: "claim-1",
        holder: "larry",
        path: "docs/stitchpadkit-contract.md",
        expiresAt: nil
      )
    ],
    proofs: [
      StitchpadProof(
        id: "p-1",
        title: "Scope locked",
        detail: "No send-key, adapter, PWA, or wake semantic edits in T4.",
        actor: "randy",
        createdAt: Date(timeIntervalSince1970: 1_782_152_280)
      )
    ],
    media: [],
    composer: .init(draft: "@jill contract draft is mapped to SwiftUI seams", canSend: true, errorMessage: nil)
  )
}
