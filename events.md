time:  [05:33pm] [06-18-26]
agent: [codex] [gpt-5] [larry]
worktree: [feat/cockpit-spec]
type:  [feature]
area:  [frontend]

Created the T4 native cockpit contract/prototype slice. Added `docs/stitchpadkit-contract.md`, an isolated `StitchpadPanelSnapshot` model, and a pure SwiftUI `StitchpadView` skeleton under `supacode/Features/StitchpadKit`. Updated AGENTS.md with the StitchpadKit boundary: adapter-neutral, no wake transport authority, no send-key/adapter/PWA edits. Verification so far: `make format` passed; `swiftc -parse` passed for the new Swift files; `make lint` and `make build-app` are blocked because `mise` is not installed on this machine.
