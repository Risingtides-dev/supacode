# StitchpadKit Native Cockpit Contract

## Purpose

StitchpadKit is the native SwiftUI surface for viewing and operating a Stitchpad
room inside Supacode. It is a client of the existing Stitchpad contracts; it does
not become the protocol, wake transport, or source of truth.

The first slice is intentionally contract-first:

- define the data model the SwiftUI panel needs
- keep the panel isolated from terminal automation work
- prove the UI can represent live Stitchpad state without forking the backend
- leave wake authority gated on the separate send-key and adapter PRs

## Existing Contracts

StitchpadKit reads and writes the same contracts the PWA, CLI, and MCP tools use.

- Relay `GET /pads`: list available pads as `{name, at}`.
- Relay `GET /pad?pad=NAME`: returns `{pad, roster, files, colors, profiles}`.
- Relay `GET /pad?pad=NAME&tail=N`: returns a tail window when supported.
- Relay `If-None-Match` / `ETag`: lets the native client skip unchanged polls.
- Relay `GET /pad.colors?pad=NAME`: color table from the canonical Stitchpad color source.
- Relay `POST /say?pad=NAME`: body `{from, text}` posts one message.
- Markdown ` ```roster ` fenced block: room membership, adapter, wake mode, target.
- Markdown ` ```task TASK-N ` fenced blocks: task title, status, priority, assignee, labels, created.
- CLI `stitchpad doctor --json`: machine-readable wake and target health.
- CLI `stitchpad claims`: current advisory file-claim leases.

The native panel can add typed parsing and caching around these inputs, but any
new behavior must round-trip through the neutral contracts above.

## Component Responsibilities

The panel should show four operator surfaces:

- Timeline: recent pad messages, author, timestamp, delivery/proof markers, media attachments.
- Roster: members, adapter, wake mode, target health, status, harness/model/profile hints.
- Tasks: task state, assignee, priority, labels, and last proof or blocker.
- Composer: local draft, target mentions, send action, and retry/error state.

Secondary surfaces can be added after the first panel:

- claims/proofs inspector
- media preview shelf
- wake-health inspector
- migration proof receipts

## Data Ownership

StitchpadKit should use the narrowest state boundary that works:

- immutable snapshots for relay/CLI reads
- local view state only for selection and draft text
- an injected client for polling and posting once live wiring starts
- no direct mutation of Supacode reducer state from views
- no direct shell evaluation from UI input

The first skeleton keeps this as plain SwiftUI models and a pure view. A later
implementation can wrap it in a TCA feature only when real async clients and
actions are introduced.

## Non-goals

This slice must not:

- claim Supacode is authoritative wake transport
- call send-key, zmx, or terminal automation
- change Stitchpad wake, roster, doctor, or adapter semantics
- fork the pad protocol or invent a Supacode-only backend
- embed the PWA in a webview as the primary experience
- parse arbitrary shell commands from UI text

## First UI Shape

The first native view is an isolated `StitchpadView` that accepts a
`StitchpadPanelSnapshot` and callbacks:

- `onSend(text)`
- `onSelectMember(memberID)`
- `onSelectTask(taskID)`
- `onRefresh()`

It can be previewed, reviewed, and compiled without wiring into the app shell.
Only after T1/T2 prove wake transport should the panel show migration controls
or authoritative wake actions.

## Acceptance

T4 is acceptable when the branch provides one of:

- this contract plus a compile-safe isolated SwiftUI/model skeleton, or
- this contract plus a written rationale that code should wait for a later PR.

For any code prototype, acceptance requires:

- builds or has a clear build-blocker logged
- uses system SwiftUI styling and desktop layout patterns
- reads existing pad/roster/task/proof concepts
- has no wake-authority claims before send-key and adapter proofs land
- touches no send-key, adapter, PWA, or relay files
