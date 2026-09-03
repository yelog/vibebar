# Agent State Reliability Architecture Design

**Date:** 2026-08-28

**Status:** Confirmed

## Problem

VibeBar currently combines provider events, transcript files, local databases, process scans, and persisted snapshots into one `SessionSnapshot.status`. The UI presents the result as equally trustworthy even though the sources have very different semantics.

The most visible false states come from three assumptions:

1. A recent transcript entry can identify the current runtime phase.
2. A process CPU sample can distinguish agent work from idle or user input.
3. Every supported tool can expose and resolve structured interactions through the same attachment model.

Those assumptions do not hold across current coding agents. OpenCode, Codex app-server, Copilot SDK, and Pi RPC expose structured runtime state. Claude Code and Gemini CLI expose partial hooks for independently launched sessions but require a managed SDK or ACP process for reliable bidirectional control. Aider has no stable control protocol.

## Goals

- Stop reporting `awaitingInput` from transcript ordering or process CPU.
- Make status source and confidence explicit and persistent.
- Prevent a weaker or older source from overriding a stronger current status.
- Keep independently launched sessions observable through hooks and process liveness without overstating precision.
- Add provider-native adapters incrementally without replacing the existing local agent bus.
- Expose only the interaction actions that the active transport can actually complete.
- Preserve existing session metadata, terminal navigation, notification, and fallback behavior.

## Non-Goals

- Do not create one wire protocol that pretends every provider has identical capabilities.
- Do not parse ANSI/TUI output as a stable control protocol.
- Do not add external runtime dependencies for Claude or Copilot managed mode without a separate packaging decision.
- Do not promise structured approval or question replies for Aider.
- Do not replace the current UI information architecture in the first phase.
- Do not remove transcript parsing used for titles, tasks, summaries, or recovery metadata.

## Chosen Approach

Use a confidence-first, four-layer architecture:

1. Provider-native protocol layer.
2. Hook and extension compatibility layer.
3. Transcript and database recovery layer.
4. Process liveness and terminal-context fallback layer.

Each layer can enrich metadata, but status fields are merged according to explicit evidence strength and freshness. Product behavior is split into two modes:

- Attached monitoring: observe a session launched independently by the user. Capabilities depend on the provider's hooks or local server.
- Managed session: VibeBar launches or owns the provider protocol process. This mode may expose reliable status and structured interaction replies.

## Status Model

Keep `ToolActivityState` as the presentation state so existing UI, aggregation, notifications, and persistence continue to work. Add evidence alongside it instead of expanding the UI state enum prematurely.

```swift
public enum StatusConfidence: String, Codable, Sendable {
    case reliable
    case inferred
    case unknown
}

public enum StatusEvidence: String, Codable, Sendable {
    case providerProtocol
    case runtimeEvent
    case persistedRuntimeEvent
    case transcriptActivity
    case processLiveness
    case unknown
}
```

`SessionSnapshot` gains:

```swift
public var statusConfidence: StatusConfidence
public var statusEvidence: StatusEvidence
```

Backward decoding defaults are derived conservatively:

- `.plugin` -> `runtimeEvent` / `reliable`
- `.httpAPI` -> `providerProtocol` / `reliable`
- `.sessionFile` or `.transcriptFile` -> `transcriptActivity` / `inferred`
- `.processScan` -> `processLiveness` / `unknown`
- Other or unrecognized sources -> `unknown` / `unknown`

The default only preserves compatibility. New constructors must set evidence explicitly.

## Status Semantics

### Reliable transitions

Only structured provider events, pending interaction records, or provider-native status APIs may produce `awaitingInput`.

Examples:

- OpenCode `permission.asked` / `question.asked`.
- Codex app-server server request.
- Claude `PermissionRequest`, `PreToolUse(AskUserQuestion)`, or SDK `canUseTool`.
- Gemini ACP `requestPermission`.
- Pi RPC `extension_ui_request` or `ui_prompt_start`.

Reliable terminal transitions include provider `idle`, `Stop`, `AfterAgent`, `agent_settled`, or equivalent documented events.

### Inferred transitions

Transcript and database detectors may report:

- `running` when a recent structured transcript activity record indicates current work.
- `idle` after the activity window expires and the process remains alive.
- `unknown` when the record cannot establish either state.

They must not report `awaitingInput` merely because the last transcript record was authored by the user.

### Process fallback

Process scanning reports only:

- identity and liveness;
- PID and parent PID;
- start time;
- cwd and terminal context.

It reports status `unknown`, confidence `unknown`, and evidence `processLiveness`. CPU remains diagnostic metadata only and does not drive presentation state.

## Merge Rules

Status merge is independent from metadata enrichment.

Status precedence:

1. Active pending interaction for the same provider session.
2. Fresh provider-native protocol state.
3. Fresh runtime hook or extension event.
4. Persisted runtime event protected by a provider-specific stale policy.
5. Transcript or local database inference.
6. Process liveness.

Within the same level, the newer status event wins. A weaker source can correct stale stronger state only when a provider-specific recovery rule has positive evidence, such as OpenCode HTTP `idle` correcting an expired plugin `running` state. TTL alone never converts a long-running task to idle.

Metadata fields continue to use richest-value merging, but metadata richness must not decide status authority.

## Capability Model

Capabilities are transport-specific, not just tool-specific.

```swift
public enum AgentCapability: String, Codable, Sendable, Hashable {
    case realtimeStatus
    case permissionReply
    case questionReply
    case planReviewReply
    case cancel
    case resume
}
```

`SessionSnapshot` stores the active capability set. Older snapshots decode to an empty set. Adapters populate capabilities from version/capability negotiation or a documented static contract.

The UI renders interaction controls only when the session advertises the matching capability. A pending interaction without a reply capability remains visible but directs the user to the terminal instead of displaying a button that cannot work.

## Provider Strategy

### OpenCode

Use HTTP/OpenAPI and SSE as the primary attached-session adapter. On connection and reconnection, reconcile `/session/status`, pending permissions, and pending questions before consuming new events. Keep the plugin for compatibility and metadata enrichment, not as the sole state authority.

### Codex

Keep hooks for independently launched CLI sessions. Add an optional managed app-server adapter using stdio JSONL and version-matched schema/capability discovery. app-server owns authoritative thread status and server-request replies for managed sessions. Hook mode must not expose unsupported persistent permission choices.

### Claude Code

Keep official hooks for attached monitoring and short synchronous permission replies. Correct `AskUserQuestion` replies must include the original questions and answers. A fully managed mode requires Claude Agent SDK and therefore a separate sidecar packaging decision. Until then, do not advertise SDK-only recovery or indefinite pending behavior.

### Gemini CLI

Use hooks for attached lifecycle monitoring. Add optional ACP managed mode for structured permission replies. Do not advertise `ask_user` reply support because current ACP excludes that tool. A2A remains experimental and outside the stable path.

### Copilot

Plan a managed SDK or ACP adapter after the sidecar/runtime decision. Hooks can provide attached lifecycle monitoring. SDK-only capabilities such as `session.idle` and `respondToPermission` are not attributed to hook sessions.

### Pi and Oh My Pi

Keep installed extensions as the attached realtime path. Add RPC managed mode only when interaction replies are in scope. Use `agent_settled`, `get_state`, and `extension_ui_request/response`; do not parse the TUI.

### Aider

Expose process liveness and optional completion notifications only. Mark status as inferred or unknown. Do not expose structured interaction controls.

## Interaction Lifecycle

- The provider request ID remains the durable interaction identity.
- `InteractionStore` persists active requests for UI hydration.
- The provider's resolved/replied event is authoritative for removing an interaction.
- A local button submission does not optimistically erase provider state unless the transport contract confirms synchronous resolution.
- Hook request expiry must match the provider hook timeout. The broker must not default to a 24-hour wait for a transport whose process will be killed after approximately 600 seconds.
- Restart recovery may rehydrate a request only when the provider protocol supports pending-request replay or a pending-list endpoint.

## Error Handling

- Unknown provider events are retained for diagnostics but produce `unknown`, not `running`.
- Unsupported response choices are hidden rather than translated silently.
- Version or capability negotiation failure degrades to attached hooks or metadata-only detection.
- SSE/RPC disconnects mark protocol freshness stale, preserve process liveness, and trigger provider-specific reconciliation.
- Malformed persisted evidence decodes to `unknown` without dropping the session.
- A stale interaction remains visible as expired only long enough to explain the failure, then is cleaned from storage.

## Testing Strategy

- Pure detector tests for transcript and process semantics.
- Reducer table tests for every supported runtime event.
- Merge matrix tests covering evidence strength, freshness, stale correction, and metadata enrichment.
- Codable migration tests for old session files.
- Adapter contract tests using fixture JSONL/SSE streams and fake process transports.
- Interaction lifecycle tests for reply, timeout, reconnect, duplicate response, and provider acknowledgement.
- Manual acceptance per provider using documented event sequences.

## Rollout

1. Correct false inference without changing UI shape.
2. Add evidence, confidence, capabilities, and source-aware UI.
3. Complete OpenCode HTTP/SSE reconciliation.
4. Add Codex app-server managed mode.
5. Harden Claude hooks and add Gemini ACP managed mode.
6. Add Pi RPC and evaluate Copilot/Claude SDK sidecars after packaging decisions.
7. Keep Aider explicitly degraded.

Each phase is independently releasable. Provider-native adapters are feature-gated until their contract tests and manual acceptance pass.

## Success Criteria

- A user-authored transcript tail never causes `awaitingInput` by itself.
- CPU activity never directly changes session presentation state.
- A weaker detector cannot overwrite a fresh reliable status.
- UI communicates inferred or unknown status and hides unsupported actions.
- OpenCode pending interactions survive SSE reconnect through list reconciliation.
- Managed Codex reports app-server thread status and resolves approvals by request ID.
- Attached Claude/Gemini sessions do not claim managed-only capabilities.
- `swift test`, plugin tests, and `swift build` pass at every release phase.
