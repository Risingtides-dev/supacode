import SwiftUI

struct StitchpadView: View {
  let snapshot: StitchpadPanelSnapshot
  let onSend: (String) -> Void
  let onSelectMember: (StitchpadRosterMember.ID) -> Void
  let onSelectTask: (StitchpadTask.ID) -> Void
  let onRefresh: () -> Void

  @State private var draft: String

  init(
    snapshot: StitchpadPanelSnapshot,
    onSend: @escaping (String) -> Void = { _ in },
    onSelectMember: @escaping (StitchpadRosterMember.ID) -> Void = { _ in },
    onSelectTask: @escaping (StitchpadTask.ID) -> Void = { _ in },
    onRefresh: @escaping () -> Void = {}
  ) {
    self.snapshot = snapshot
    self.onSend = onSend
    self.onSelectMember = onSelectMember
    self.onSelectTask = onSelectTask
    self.onRefresh = onRefresh
    _draft = State(initialValue: snapshot.composer.draft)
  }

  var body: some View {
    VStack(spacing: 0) {
      StitchpadHeaderView(snapshot: snapshot, onRefresh: onRefresh)
      Divider()
      HStack(spacing: 0) {
        StitchpadTimelineView(snapshot: snapshot)
          .frame(minWidth: 420, maxWidth: .infinity, maxHeight: .infinity)
        Divider()
        StitchpadInspectorView(
          snapshot: snapshot,
          onSelectMember: onSelectMember,
          onSelectTask: onSelectTask
        )
        .frame(width: 320)
      }
      Divider()
      StitchpadComposerView(
        draft: $draft,
        canSend: snapshot.composer.canSend,
        errorMessage: snapshot.composer.errorMessage,
        onSend: submitDraft
      )
    }
    .frame(minWidth: 760, minHeight: 520)
  }

  private func submitDraft() {
    let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty, snapshot.composer.canSend else { return }
    onSend(text)
    draft = ""
  }
}

private struct StitchpadHeaderView: View {
  let snapshot: StitchpadPanelSnapshot
  let onRefresh: () -> Void

  var body: some View {
    HStack(spacing: 12) {
      VStack(alignment: .leading, spacing: 2) {
        Text(snapshot.padName)
          .font(.headline)
        Text(sourceLabel)
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      Spacer()
      Label("\(snapshot.roster.count) members", systemImage: "person.2")
        .font(.caption)
        .foregroundStyle(.secondary)
      Label("\(snapshot.tasks.count) tasks", systemImage: "checklist")
        .font(.caption)
        .foregroundStyle(.secondary)
      Button {
        onRefresh()
      } label: {
        Label("Refresh", systemImage: "arrow.clockwise")
      }
      .buttonStyle(.borderless)
      .help("Refresh Stitchpad state")
    }
    .padding(12)
  }

  private var sourceLabel: String {
    switch snapshot.source {
    case .relay(let baseURL, let etag):
      let host = baseURL?.host(percentEncoded: false) ?? "relay"
      return etag.map { "\(host) · ETag \($0)" } ?? host
    case .localPad(let path):
      return path
    }
  }
}

private struct StitchpadTimelineView: View {
  let snapshot: StitchpadPanelSnapshot

  var body: some View {
    ScrollView {
      LazyVStack(alignment: .leading, spacing: 12) {
        ForEach(snapshot.timeline) { message in
          StitchpadMessageRow(
            message: message,
            proofs: snapshot.proofs.filter { message.proofIDs.contains($0.id) },
            attachments: snapshot.media.filter { message.attachments.contains($0.id) }
          )
        }
      }
      .padding()
    }
  }
}

private struct StitchpadMessageRow: View {
  let message: StitchpadMessage
  let proofs: [StitchpadProof]
  let attachments: [StitchpadMediaItem]

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack(spacing: 8) {
        Text("@\(message.author)")
          .font(.subheadline)
          .fontWeight(.semibold)
        if let createdAt = message.createdAt {
          Text(createdAt.formatted(date: .omitted, time: .shortened))
            .font(.caption)
            .monospacedDigit()
            .foregroundStyle(.secondary)
        }
        Spacer()
        if !message.addressedMembers.isEmpty {
          Text(message.addressedMembers.map { "@\($0)" }.joined(separator: " "))
            .font(.caption)
            .foregroundStyle(.secondary)
            .lineLimit(1)
        }
      }
      Text(message.body)
        .textSelection(.enabled)
        .frame(maxWidth: .infinity, alignment: .leading)
      if !proofs.isEmpty || !attachments.isEmpty {
        StitchpadEvidenceStrip(proofs: proofs, attachments: attachments)
      }
    }
    .padding(12)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(.regularMaterial, in: .rect(cornerRadius: 12))
  }
}

private struct StitchpadEvidenceStrip: View {
  let proofs: [StitchpadProof]
  let attachments: [StitchpadMediaItem]

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      ForEach(proofs) { proof in
        Label(proof.title, systemImage: "checkmark.seal")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      ForEach(attachments) { item in
        Label(item.title ?? item.url.lastPathComponent, systemImage: systemImage(for: item.kind))
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
  }

  private func systemImage(for kind: StitchpadMediaItem.Kind) -> String {
    switch kind {
    case .image: "photo"
    case .video: "play.rectangle"
    case .audio: "waveform"
    case .link: "link"
    case .file: "doc"
    }
  }
}

private struct StitchpadInspectorView: View {
  let snapshot: StitchpadPanelSnapshot
  let onSelectMember: (StitchpadRosterMember.ID) -> Void
  let onSelectTask: (StitchpadTask.ID) -> Void

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 16) {
        StitchpadInspectorSection(title: "Roster", systemImage: "person.2") {
          ForEach(snapshot.roster) { member in
            Button {
              onSelectMember(member.id)
            } label: {
              StitchpadRosterRow(member: member)
            }
            .buttonStyle(.plain)
            .help("Inspect @\(member.name)")
          }
        }
        StitchpadInspectorSection(title: "Tasks", systemImage: "checklist") {
          ForEach(snapshot.tasks) { task in
            Button {
              onSelectTask(task.id)
            } label: {
              StitchpadTaskRow(task: task)
            }
            .buttonStyle(.plain)
            .help("Inspect task \(task.id)")
          }
        }
        StitchpadInspectorSection(title: "Claims & Proofs", systemImage: "doc.badge.gearshape") {
          ForEach(snapshot.claims) { claim in
            Label("\(claim.holder): \(claim.path)", systemImage: "lock")
              .font(.caption)
              .foregroundStyle(.secondary)
              .lineLimit(2)
          }
          ForEach(snapshot.proofs) { proof in
            Label(proof.title, systemImage: "checkmark.seal")
              .font(.caption)
              .foregroundStyle(.secondary)
              .lineLimit(2)
          }
        }
      }
      .padding()
    }
  }
}

private struct StitchpadInspectorSection<Content: View>: View {
  let title: LocalizedStringKey
  let systemImage: String
  @ViewBuilder let content: () -> Content

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Label(title, systemImage: systemImage)
        .font(.subheadline)
        .fontWeight(.semibold)
      VStack(alignment: .leading, spacing: 6) {
        content()
      }
      .frame(maxWidth: .infinity, alignment: .leading)
    }
  }
}

private struct StitchpadRosterRow: View {
  let member: StitchpadRosterMember

  var body: some View {
    HStack(spacing: 8) {
      Image(systemName: statusImage)
        .foregroundStyle(.secondary)
        .frame(width: 16)
        .accessibilityHidden(true)
      VStack(alignment: .leading, spacing: 2) {
        Text("@\(member.name)")
          .lineLimit(1)
        Text(subtitle)
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(1)
      }
      Spacer(minLength: 0)
      Text(member.status.label)
        .font(.caption2)
        .foregroundStyle(.secondary)
    }
    .padding(8)
    .contentShape(.rect)
  }

  private var statusImage: String {
    switch member.status {
    case .operatorUser: "person.crop.circle"
    case .online: "checkmark.circle"
    case .offline: "circle"
    case .warning: "exclamationmark.triangle"
    case .unknown: "questionmark.circle"
    }
  }

  private var subtitle: String {
    [member.adapter, member.wakeMode, member.harness, member.model]
      .compactMap { $0 }
      .filter { !$0.isEmpty }
      .joined(separator: " · ")
  }
}

private struct StitchpadTaskRow: View {
  let task: StitchpadTask

  var body: some View {
    VStack(alignment: .leading, spacing: 3) {
      HStack {
        Text(task.id)
          .font(.caption)
          .monospaced()
          .foregroundStyle(.secondary)
        Text(task.status)
          .font(.caption)
          .foregroundStyle(.secondary)
        Spacer(minLength: 0)
        Text(task.priority)
          .font(.caption2)
          .foregroundStyle(.secondary)
      }
      Text(task.title)
        .lineLimit(2)
      if let assignee = task.assignee {
        Text("@\(assignee)")
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(1)
      }
    }
    .padding(8)
    .contentShape(.rect)
  }
}

private struct StitchpadComposerView: View {
  @Binding var draft: String
  let canSend: Bool
  let errorMessage: String?
  let onSend: () -> Void

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack(alignment: .bottom, spacing: 8) {
        TextField("Message Stitchpad", text: $draft, axis: .vertical)
          .textFieldStyle(.plain)
          .lineLimit(1...4)
        Button {
          onSend()
        } label: {
          Label("Send", systemImage: "paperplane")
        }
        .disabled(!canSend || draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        .keyboardShortcut(.return, modifiers: .command)
        .help("Send message (Command-Return)")
      }
      if let errorMessage {
        Text(errorMessage)
          .font(.caption)
          .foregroundStyle(.secondary)
      }
    }
    .padding(12)
  }
}

#Preview("Stitchpad cockpit") {
  StitchpadView(snapshot: .sample)
}
