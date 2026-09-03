# Agent State Reliability Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Replace false transcript/CPU state inference with evidence-aware status merging, then add provider-native state and interaction adapters in independently releasable phases.

**Architecture:** Keep `SessionSnapshot`, the local agent socket, and existing UI flow, but separate status authority from metadata richness. Provider protocols and runtime events produce reliable state, transcript/database detectors provide inferred recovery, and process scanning provides liveness only. Per-session confidence and capabilities prevent the UI from presenting guessed state or unsupported controls as authoritative.

**Tech Stack:** Swift 6.2, Swift Package Manager, Swift Testing, Foundation URLSession/SSE, Foundation Process/JSONL, Unix sockets, SQLite3, Node test runner for bundled plugins, macOS 13+

---

## Scope And Delivery Order

- Phase 1 is the immediate correctness release and should ship before protocol work.
- Phase 2 changes persisted models and UI presentation; complete migration tests before release.
- Phases 3-6 are feature-gated provider adapters and may ship separately.
- Do not modify the unrelated current changes in `plugins/opencode-vibebar-plugin/index.js`, its test, or the existing 2026-08-27 OpenCode plan files unless the implementation task explicitly requires integration and the concurrent work has been reconciled first.
- Commit steps below are suggested checkpoints only. Do not create commits unless the user explicitly requests them during execution.

## Phase 1: Stop False State Inference

### Task 1: Make Claude transcript detection activity-only

**Files:**
- Modify: `Sources/VibeBarCore/ClaudeTranscriptDetector.swift:517-567`
- Modify: `Tests/VibeBarCoreTests/ClaudeTranscriptDetectorTests.swift`

**Step 1: Write failing transcript tests**

Add fixtures that prove:

```swift
// Old user-authored tail, process still alive.
#expect(session.status == .idle)

// Fresh user-authored tail within the activity window.
#expect(session.status == .running)

// Old assistant-authored tail.
#expect(session.status == .idle)
```

Also retain existing title, last-user-message, retry-summary, and status-anchor assertions.

**Step 2: Run the focused test and verify the old behavior fails**

Run: `swift test --filter ClaudeTranscriptDetectorTests`

Expected: the old user-tail fixture returns `.awaitingInput` instead of `.idle`.

**Step 3: Implement the minimal state rule**

Change `deriveInfo(from:now:)` to:

```swift
let status: ToolActivityState
if let freshest, now.timeIntervalSince(freshest) < 2.5 {
    status = .running
} else {
    status = .idle
}
```

Remove the transcript-only `.awaitingInput` branch. Preserve metadata extraction and existing retry summary behavior.

**Step 4: Run focused tests**

Run: `swift test --filter ClaudeTranscriptDetectorTests`

Expected: PASS.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `fix(claude): stop inferring input waits from transcripts`

### Task 2: Make Gemini transcript detection activity-only

**Files:**
- Modify: `Sources/VibeBarCore/GeminiTranscriptDetector.swift:309-352`
- Modify: `Tests/VibeBarCoreTests/GeminiTranscriptDetectorTests.swift`

**Step 1: Write failing Gemini tests**

Cover:

- old `user` tail with low CPU -> `.idle`;
- fresh `user` tail -> `.running`;
- fresh `gemini` tail -> `.running`;
- old `gemini` tail -> `.idle`;
- CPU-only activity does not create `.awaitingInput`.

**Step 2: Verify failure**

Run: `swift test --filter GeminiTranscriptDetectorTests`

Expected: old `user` tail returns `.awaitingInput`.

**Step 3: Remove the waiting inference**

Keep the current temporary CPU behavior until Task 3 isolates process evidence, but reduce the status outcomes to `.running` or `.idle`:

```swift
if isCPUActive {
    status = .running
} else if let freshest, now.timeIntervalSince(freshest) < 2.5 {
    status = .running
} else {
    status = .idle
}
```

**Step 4: Verify focused tests**

Run: `swift test --filter GeminiTranscriptDetectorTests`

Expected: PASS.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `fix(gemini): stop inferring input waits from transcripts`

### Task 3: Make process scanning liveness-only

**Files:**
- Modify: `Sources/VibeBarCore/ProcessScanner.swift:18-123`
- Modify: `Tests/VibeBarCoreTests/DetectorSupportProcessTests.swift`
- Modify: `Tests/VibeBarCoreTests/CompositeSessionDetectorTests.swift`

**Step 1: Add failing process fallback tests**

Create high-CPU and low-CPU process fixtures and assert both produce:

```swift
#expect(session.status == .unknown)
#expect(session.source == .processScan)
```

Continue asserting correct tool identity, PID, cwd, start time, notes, and terminal context.

**Step 2: Verify failure**

Run: `swift test --filter DetectorSupportProcessTests`

Expected: high CPU returns `.running` and low CPU returns `.idle`.

**Step 3: Implement liveness-only output**

Replace the CPU threshold state with `.unknown`. Keep CPU in `notes` for diagnostics. Do not use it in merge priority.

**Step 4: Verify focused detector and merge tests**

Run: `swift test --filter DetectorSupportProcessTests`

Run: `swift test --filter CompositeSessionDetectorTests`

Expected: PASS; process fallback still discovers sessions but does not override richer state.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `fix(core): treat process scans as liveness evidence`

### Task 4: Replace event-name substring guesses with explicit mappings

**Files:**
- Modify: `Sources/VibeBarCore/AgentEventReducer.swift:13-79`
- Modify: `Tests/VibeBarCoreTests/AgentEventReducerTests.swift`

**Step 1: Add table-driven failing tests**

Test documented event names for all current event sources:

- Claude: `session_start`, `user_prompt_submit`, `pre_tool_use`, `post_tool_use`, `permission_request`, `stop`, `session_end`.
- Codex: the managed hook names in `CodexHookInstaller.managedEvents`.
- Gemini: `before_agent`, `after_agent`, `before_tool`, `after_tool`, `notification`.
- OpenCode/Pi/OMP explicit status events.
- Unknown values such as `prompt_cache_updated`, `toolbox_ready`, and `progressive_hint`.

Assert unknown values preserve an existing reliable state only when the event provides no status and otherwise return `.unknown`; they must not default to `.running` by substring.

**Step 2: Verify failure**

Run: `swift test --filter AgentEventReducerTests`

Expected: synthetic unknown events are guessed as running or awaiting input.

**Step 3: Implement source-aware explicit event tables**

Keep explicit `event.status` highest priority. Normalize spelling once, then switch on documented names. Delete generic `contains("permission")`, `contains("prompt")`, `contains("run")`, and `contains("tool")` fallbacks.

Return `previous?.status ?? .unknown` for an unrecognized event. Do not manufacture `.running` for a new event name.

**Step 4: Verify focused tests**

Run: `swift test --filter AgentEventReducerTests`

Expected: PASS.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `fix(agent): use explicit runtime event semantics`

### Task 5: Lock source precedence before model migration

**Files:**
- Modify: `Sources/VibeBarCore/CompositeSessionDetector.swift:185-345`
- Modify: `Sources/VibeBarApp/AppModel.swift:1262-1388,1575-1721`
- Modify: `Tests/VibeBarCoreTests/CompositeSessionDetectorTests.swift`
- Modify: `Tests/VibeBarAppTests/AppModelTests.swift`

**Step 1: Add failing merge matrix tests**

Cover:

- plugin running + transcript idle -> plugin running;
- plugin awaiting input + process unknown -> plugin awaiting input;
- HTTP idle + process unknown -> HTTP idle;
- transcript running + process unknown -> transcript running;
- process unknown still fills cwd/terminal context;
- stale OpenCode plugin running is corrected only by positive HTTP/SQLite idle evidence;
- metadata richness never changes status authority.

**Step 2: Verify current failures**

Run: `swift test --filter CompositeSessionDetectorTests`

Run: `swift test --filter AppModelTests`

Expected: at least the metadata-rich weaker-source cases expose current selection behavior.

**Step 3: Separate status selection from metadata merging**

Add a private status-authority helper. Keep the current documented order:

```text
plugin/runtime event > HTTP API > session file/transcript > process scan
```

Retain explicit OpenCode stale correction and existing Claude/Codex protection rules. Remove `richnessScore` from status choice; continue using it for metadata only.

**Step 4: Verify Phase 1**

Run:

```bash
swift test --filter ClaudeTranscriptDetectorTests
swift test --filter GeminiTranscriptDetectorTests
swift test --filter DetectorSupportProcessTests
swift test --filter AgentEventReducerTests
swift test --filter CompositeSessionDetectorTests
swift test --filter AppModelTests
swift test
swift build
```

Expected: all commands PASS.

**Step 5: Manual Phase 1 acceptance**

- Leave Claude and Gemini idle, switch terminal focus repeatedly, and confirm no false running/input-wait transitions.
- Submit prompts with plugins disabled and confirm the transcript fallback reports recent activity as running, then idle, never awaiting input.
- Confirm process-only Aider/Copilot sessions remain visible with unknown status.
- Confirm OpenCode pending interactions remain sticky until provider acknowledgement.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `fix(session): enforce runtime status source precedence`

## Phase 2: Add Evidence, Confidence, And Capabilities

### Task 6: Add backward-compatible status evidence to session models

**Files:**
- Modify: `Sources/VibeBarCore/Models.swift:560-647`
- Modify: `Tests/VibeBarCoreTests/AgentMessageTests.swift`
- Modify: `Tests/VibeBarAppTests/AppModelTests.swift`

**Step 1: Write failing model tests**

Add Codable tests for:

- round-trip of every `StatusConfidence` and `StatusEvidence` case;
- decoding a pre-change `SessionSnapshot` without the new keys;
- old plugin, HTTP, transcript, session-file, and process snapshots receiving conservative defaults;
- explicit evidence surviving `SessionFileStore` round-trip.

**Step 2: Verify failure**

Run: `swift test --filter AgentMessageTests`

Expected: new model symbols do not exist.

**Step 3: Add the model types and defaults**

Add:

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

Add `statusConfidence` and `statusEvidence` to `SessionSnapshot`. Implement explicit decoding defaults so existing files remain readable. Do not change `ToolActivityState` in this task.

**Step 4: Populate evidence at every constructor**

Update current constructors in:

- `Sources/VibeBarCore/ProcessScanner.swift`
- `Sources/VibeBarCore/ClaudeTranscriptDetector.swift`
- `Sources/VibeBarCore/GeminiTranscriptDetector.swift`
- `Sources/VibeBarCore/CodexSessionDetector.swift`
- `Sources/VibeBarCore/OpenCodeHTTPDetector.swift`
- `Sources/VibeBarAgent/main.swift`

Use reliable/providerProtocol for provider APIs, reliable/runtimeEvent for current hooks/extensions, inferred/transcriptActivity for transcript and database fallback, and unknown/processLiveness for process scans.

**Step 5: Verify model and detector tests**

Run: `swift test --filter AgentMessageTests`

Run: `swift test --filter AppModelTests`

Expected: PASS.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(core): persist session status evidence`

### Task 7: Make merge precedence evidence-driven

**Files:**
- Modify: `Sources/VibeBarCore/CompositeSessionDetector.swift`
- Modify: `Sources/VibeBarApp/AppModel.swift:1262-1388,1575-1721`
- Modify: `Tests/VibeBarCoreTests/CompositeSessionDetectorTests.swift`
- Modify: `Tests/VibeBarAppTests/AppModelTests.swift`

**Step 1: Extend the merge matrix**

Assert:

- reliable always beats inferred when both are fresh;
- unknown process liveness never changes a known state;
- newer reliable state beats older reliable state;
- inferred state may replace stale inferred state;
- provider-specific positive recovery may correct stale reliable state;
- the selected status carries the selected source's confidence/evidence/status timestamps as one atomic group.

**Step 2: Verify failure**

Run: `swift test --filter AppModelTests`

Expected: confidence/evidence are not yet merged atomically.

**Step 3: Implement atomic status-group merging**

Move these together whenever status authority changes:

```text
status
statusSince
idleSince
lastOutputAt
lastInputAt
statusConfidence
statusEvidence
```

Do not copy individual timestamps from a weaker source after selecting a stronger status.

**Step 4: Verify focused tests**

Run: `swift test --filter CompositeSessionDetectorTests`

Run: `swift test --filter AppModelTests`

Expected: PASS.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `refactor(session): merge status evidence atomically`

### Task 8: Add transport capabilities and capability-aware actions

**Files:**
- Modify: `Sources/VibeBarCore/Models.swift`
- Create: `Sources/VibeBarCore/AgentCapabilities.swift`
- Modify: `Sources/VibeBarApp/AppModel.swift:359-380`
- Modify: `Sources/VibeBarApp/SessionInteractionContentView.swift`
- Modify: `Sources/VibeBarApp/StatusItemController.swift`
- Modify: `Tests/VibeBarAppTests/InteractionActionHandlerTests.swift`
- Modify: `Tests/VibeBarAppTests/SessionDisplayFormatterTests.swift`

**Step 1: Write failing capability tests**

Cover:

- OpenCode HTTP/plugin session exposes permission and question reply only when its reply transport is active;
- Codex hook session does not expose persistent permission or experimental question reply unless negotiated;
- Claude hook interaction exposes only the decisions encoded by the current hook bridge;
- Gemini attached transcript/process session exposes no reply capability;
- Pi extension session exposes realtime status but no RPC reply capability;
- Aider process session exposes no controls;
- unsupported pending interactions show a terminal-navigation action instead of reply buttons.

**Step 2: Verify failure**

Run: `swift test --filter InteractionActionHandlerTests`

Expected: controls currently depend on interaction shape rather than transport capability.

**Step 3: Add the capability types**

Add `AgentCapability` and a backward-compatible `Set<AgentCapability>` on `SessionSnapshot`. Create a small registry/helper that returns only documented current capabilities from tool + source + transport context. Keep provider-specific protocol negotiation able to override the static default later.

**Step 4: Gate app actions and UI**

Before `InteractionActionHandler.submit`, verify the capability matches `InteractionKind`. In both menu and notch interaction views, hide unsupported decision buttons and show the existing terminal navigation path.

**Step 5: Verify focused tests**

Run: `swift test --filter InteractionActionHandlerTests`

Run: `swift test --filter SessionDisplayFormatterTests`

Expected: PASS.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(app): gate interaction controls by transport capability`

### Task 9: Surface inferred and unknown status without UI churn

**Files:**
- Modify: `Sources/VibeBarApp/SessionDisplayFormatter.swift`
- Modify: `Sources/VibeBarApp/StatusItemController.swift`
- Modify: `Sources/VibeBarApp/NotchExpandedBodyView.swift`
- Modify: `Sources/VibeBarCore/L10nStrings.swift`
- Modify: localization resource files used by `L10n`
- Modify: `Tests/VibeBarAppTests/SessionDisplayFormatterTests.swift`

**Step 1: Write failing presentation tests**

Assert:

- reliable states keep existing labels;
- inferred running/idle include a concise localized inferred marker in details or accessibility text;
- unknown process sessions show a neutral active-session label rather than idle/running;
- summary counts continue to use `ToolActivityState` without counting unknown as running;
- VoiceOver text includes confidence.

**Step 2: Verify failure**

Run: `swift test --filter SessionDisplayFormatterTests`

Expected: no confidence presentation exists.

**Step 3: Implement minimal presentation**

Do not add badges to every row by default. Preserve the current compact layout and expose confidence in the secondary status text, tooltip, and accessibility label. Use existing visual language and localization patterns.

**Step 4: Verify Phase 2**

Run:

```bash
swift test --filter AgentMessageTests
swift test --filter CompositeSessionDetectorTests
swift test --filter AppModelTests
swift test --filter InteractionActionHandlerTests
swift test --filter SessionDisplayFormatterTests
swift test
swift build
```

Expected: PASS.

**Step 5: Manual migration acceptance**

- Launch against existing session JSON files and confirm they decode.
- Confirm process-only tools display as unknown/inferred, not falsely idle.
- Confirm OpenCode/Claude/Pi plugin sessions retain existing compact labels.
- Confirm unsupported interaction buttons no longer appear.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(app): disclose inferred agent status`

## Phase 3: Make OpenCode HTTP/SSE Authoritative

### Task 10: Add an OpenCode SSE parser and reconnecting stream actor

**Files:**
- Create: `Sources/VibeBarCore/ServerSentEvent.swift`
- Create: `Sources/VibeBarCore/OpenCodeEventStream.swift`
- Create: `Tests/VibeBarCoreTests/ServerSentEventTests.swift`
- Create: `Tests/VibeBarCoreTests/OpenCodeEventStreamTests.swift`

**Step 1: Write parser and lifecycle tests**

Use fixture byte chunks to cover split lines, multiple `data:` lines, heartbeat comments, malformed JSON, disconnect, reconnect backoff, cancellation, and `server.instance.disposed`.

**Step 2: Verify failure**

Run: `swift test --filter ServerSentEventTests`

Expected: parser does not exist.

**Step 3: Implement the minimal reusable SSE parser**

Keep framing independent from OpenCode payload types. Return complete events only after a blank line. Bound the pending buffer and discard oversized malformed frames.

**Step 4: Implement the OpenCode stream actor**

Use `URLSession.bytes(for:)` on macOS 13+, injected session/clock for tests, bounded exponential reconnect, and cooperative cancellation. Emit typed events plus a connection-state callback.

**Step 5: Verify tests**

Run: `swift test --filter ServerSentEventTests`

Run: `swift test --filter OpenCodeEventStreamTests`

Expected: PASS.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(opencode): add reconnecting SSE event stream`

### Task 11: Reconcile OpenCode state and pending interactions

**Files:**
- Modify: `Sources/VibeBarCore/OpenCodeHTTPDetector.swift`
- Create: `Sources/VibeBarCore/OpenCodeProviderAdapter.swift`
- Modify: `Sources/VibeBarApp/AppModel.swift`
- Modify: `Tests/VibeBarCoreTests/OpenCodeHTTPDetectorTests.swift`
- Create: `Tests/VibeBarCoreTests/OpenCodeProviderAdapterTests.swift`
- Modify: `Tests/VibeBarAppTests/AppModelTests.swift`

**Step 1: Write failing adapter contract tests**

Cover startup and reconnect sequence:

```text
health -> OpenAPI/capability check -> session status -> permission list -> question list -> SSE
```

Cover `session.status`, `session.idle`, `permission.asked/replied`, `question.asked/replied/rejected`, duplicate events, missed SSE events recovered by lists, and provider disposal.

**Step 2: Verify failure**

Run: `swift test --filter OpenCodeProviderAdapterTests`

Expected: adapter does not exist.

**Step 3: Implement reconciliation**

Use session ID and provider request ID as durable keys. Mark API/SSE states `reliable/providerProtocol`. On reconnect, diff pending lists against `InteractionStore`; remove only requests absent from the authoritative list or explicitly resolved.

**Step 4: Integrate without replacing the current fallback**

App startup starts adapters only for configured/healthy local instances. Keep plugin, SQLite, and process sources as fallback. Ensure concurrent existing OpenCode plugin worktree changes are reviewed before modifying the plugin.

**Step 5: Verify OpenCode paths**

Run:

```bash
swift test --filter OpenCodeHTTPDetectorTests
swift test --filter OpenCodeProviderAdapterTests
swift test --filter AppModelTests
node --test plugins/opencode-vibebar-plugin/index.test.js
swift test
swift build
```

Expected: PASS.

**Step 6: Manual OpenCode acceptance**

- Start one and multiple OpenCode server instances.
- Trigger busy, retry, idle, permission, single/multi-question, reject, abort, and server restart.
- Disconnect SSE during a pending interaction and verify list reconciliation restores it once without duplication.
- Confirm HTTP/SSE corrects stale plugin running only with positive provider evidence.

**Step 7: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(opencode): reconcile authoritative server state`

## Phase 4: Add Codex App-Server Managed Mode

### Task 12: Build a version-aware JSONL RPC transport

**Files:**
- Create: `Sources/VibeBarCore/JSONLProcessTransport.swift`
- Create: `Sources/VibeBarCore/CodexAppServerProtocol.swift`
- Create: `Sources/VibeBarCore/CodexAppServerClient.swift`
- Create: `Tests/VibeBarCoreTests/JSONLProcessTransportTests.swift`
- Create: `Tests/VibeBarCoreTests/CodexAppServerClientTests.swift`

**Step 1: Write transport tests**

Cover partial lines, concurrent request IDs, notifications, server-initiated requests, stderr isolation, process exit, cancellation, malformed frames, and a maximum frame size.

**Step 2: Verify failure**

Run: `swift test --filter JSONLProcessTransportTests`

Expected: transport does not exist.

**Step 3: Implement process transport**

Spawn `codex app-server` with separate stdin/stdout/stderr pipes. Use an actor for request correlation and a task for line decoding. Terminate the child on cancellation and never block a cooperative executor with `waitUntilExit()`.

**Step 4: Implement initialization and capabilities**

Send `initialize`, then `initialized`. Record server version/capabilities and reject unsupported methods before exposing them to the app. Treat WebSocket transport as out of scope.

**Step 5: Verify focused tests**

Run: `swift test --filter JSONLProcessTransportTests`

Run: `swift test --filter CodexAppServerClientTests`

Expected: PASS.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(codex): add app-server JSONL client`

### Task 13: Map Codex thread state and server requests

**Files:**
- Create: `Sources/VibeBarCore/CodexManagedSessionAdapter.swift`
- Modify: `Sources/VibeBarCore/Models.swift`
- Modify: `Sources/VibeBarApp/AppModel.swift`
- Modify: `Sources/VibeBarApp/InteractionActionHandler.swift`
- Modify: `Tests/VibeBarCoreTests/CodexAppServerClientTests.swift`
- Create: `Tests/VibeBarCoreTests/CodexManagedSessionAdapterTests.swift`
- Modify: `Tests/VibeBarAppTests/InteractionActionHandlerTests.swift`

**Step 1: Write mapping tests**

Cover:

- `active` -> running;
- `active + waitingOnApproval` -> awaiting input with permission interaction;
- pending `requestUserInput` -> awaiting input with question capability only when negotiated;
- `idle` -> idle;
- `systemError` -> unknown/error metadata without pretending stopped;
- `notLoaded` -> unknown, never stopped;
- command/file/permission approval decisions preserve the original JSON-RPC request ID;
- `serverRequest/resolved` removes the pending interaction idempotently.

**Step 2: Verify failure**

Run: `swift test --filter CodexManagedSessionAdapterTests`

Expected: adapter does not exist.

**Step 3: Implement managed snapshots and interactions**

Set `reliable/providerProtocol` and capabilities from negotiation. Keep hook session IDs and app-server thread IDs distinct unless provider identity proves correlation.

**Step 4: Gate hook-mode choices**

Update `CodexInteractionBridge` and UI tests so hook mode exposes only decisions supported by the installed Codex hook schema. Do not silently map persistent allow to allow-once.

**Step 5: Verify focused tests**

Run: `swift test --filter CodexManagedSessionAdapterTests`

Run: `swift test --filter CodexInteractionBridgeTests`

Run: `swift test --filter InteractionActionHandlerTests`

Expected: PASS.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(codex): map managed thread state and approvals`

### Task 14: Expose managed Codex mode and validate end-to-end

**Files:**
- Modify: `Sources/VibeBarCore/CLISettingsConfiguration.swift`
- Modify: `Sources/VibeBarApp/CLISettingsView.swift`
- Modify: `Sources/VibeBarApp/AppModel.swift`
- Modify: `Sources/VibeBarCore/L10nStrings.swift`
- Modify: `README.md`
- Modify: `README_zh.md`
- Modify: `Tests/VibeBarCoreTests/CLISettingsConfigurationTests.swift`

**Step 1: Add failing configuration tests**

Assert managed app-server mode is opt-in, capability-checked, and independent from attached hook/session-file monitoring.

**Step 2: Implement settings and lifecycle**

Present two explicit modes: attached monitoring and VibeBar-managed. Starting/stopping managed mode owns the app-server child process and does not alter user hook configuration.

**Step 3: Run Phase 4 validation**

Run:

```bash
swift test --filter JSONLProcessTransportTests
swift test --filter CodexAppServerClientTests
swift test --filter CodexManagedSessionAdapterTests
swift test --filter CodexInteractionBridgeTests
swift test --filter CLISettingsConfigurationTests
swift test
swift build
```

Expected: PASS.

**Step 4: Manual Codex acceptance**

- Start a managed thread, submit a prompt, execute a tool, approve once, approve for session when advertised, reject, ask a question when advertised, interrupt, and close.
- Kill/restart app-server and confirm stale requests disappear through provider resolution.
- Launch a separate normal Codex TUI and confirm hook mode remains separate and does not claim managed capabilities.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(app): expose managed codex sessions`

## Phase 5: Harden Claude Hooks And Add Gemini ACP

### Task 15: Make Claude hook interactions protocol-correct and timeout-safe

**Files:**
- Modify: `plugins/claude-vibebar-plugin/hooks/hooks.json`
- Modify: `plugins/claude-vibebar-plugin/scripts/emit.js`
- Modify: Claude plugin test files under `plugins/claude-vibebar-plugin/`
- Modify: `Sources/VibeBarAgent/main.swift:355-433`
- Modify: `Sources/VibeBarCore/InteractionBrokerState.swift`
- Modify: `Tests/VibeBarCoreTests/InteractionBrokerStateTests.swift`
- Modify: `Tests/VibeBarAppTests/InteractionActionHandlerTests.swift`

**Step 1: Add failing hook contract tests**

Cover:

- PermissionRequest allow and deny payloads;
- PreToolUse AskUserQuestion returns original questions plus answers in `updatedInput`;
- Notification is observation-only;
- provider hook timeout becomes `expiresAt` and broker wait duration;
- duplicate UI reply is idempotent;
- expired requests return the configured conservative decision;
- agent restart does not present a dead request as actionable.

**Step 2: Verify failure**

Run the Claude plugin's existing Node test command and focused Swift interaction tests.

Expected: timeout and complete AskUserQuestion payload cases expose gaps.

**Step 3: Implement exact hook payloads**

Keep permission and question bridges separate where their output schemas differ. Populate `expiresAt` below the configured provider hook timeout; remove the broker's implicit 24-hour fallback for hook transports.

**Step 4: Verify hook and Swift tests**

Run the plugin tests, `swift test --filter InteractionBrokerStateTests`, and `swift test --filter InteractionActionHandlerTests`.

Expected: PASS.

**Step 5: Manual Claude acceptance**

Trigger PermissionRequest, AskUserQuestion, Stop, abnormal termination, and a delayed/expired decision. Confirm unsupported network permission notification remains terminal-only.

**Step 6: Suggested checkpoint**

Suggested commit if explicitly requested: `fix(claude): make hook interaction replies protocol-correct`

### Task 16: Build a Gemini ACP managed adapter

**Files:**
- Create: `Sources/VibeBarCore/GeminiACPProtocol.swift`
- Create: `Sources/VibeBarCore/GeminiACPClient.swift`
- Create: `Sources/VibeBarCore/GeminiManagedSessionAdapter.swift`
- Create: `Tests/VibeBarCoreTests/GeminiACPClientTests.swift`
- Modify: `Sources/VibeBarCore/CLISettingsConfiguration.swift`
- Modify: `Sources/VibeBarApp/CLISettingsView.swift`
- Modify: `Sources/VibeBarApp/AppModel.swift`
- Modify: `Sources/VibeBarApp/InteractionActionHandler.swift`

**Step 1: Write ACP fixture tests**

Cover initialize/authenticate, new/load session, prompt, cancel, session updates, dynamic permission options, permission cancellation, process exit, and unknown capabilities.

Explicitly assert:

```swift
#expect(!session.capabilities.contains(.questionReply))
```

because current Gemini ACP excludes `ask_user`.

**Step 2: Verify failure**

Run: `swift test --filter GeminiACPClientTests`

Expected: client does not exist.

**Step 3: Implement using the shared JSONL transport**

Spawn `gemini --acp`, keep stderr separate, negotiate capabilities, map `requestPermission` options without hard-coding option IDs, and expose cancel. Do not implement A2A in the stable adapter.

**Step 4: Add opt-in managed mode**

Keep attached hook/transcript monitoring independent. Managed ACP sessions advertise realtime status, permission reply, cancel, and resume only when negotiated.

**Step 5: Verify Phase 5**

Run:

```bash
swift test --filter GeminiACPClientTests
swift test --filter GeminiTranscriptDetectorTests
swift test --filter CLISettingsConfigurationTests
swift test --filter InteractionActionHandlerTests
swift test
swift build
```

Expected: PASS.

**Step 6: Manual Gemini acceptance**

- Start managed ACP, submit and cancel prompts, approve each dynamic permission option, and terminate the child.
- Confirm attached normal Gemini CLI remains monitor-only.
- Trigger `ask_user` in a normal TUI and confirm VibeBar does not claim it can answer through ACP.

**Step 7: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(gemini): add managed ACP sessions`

## Phase 6: Pi RPC, Copilot Evaluation, And Explicit Degradation

### Task 17: Add optional Pi-family RPC managed sessions

**Files:**
- Create: `Sources/VibeBarCore/PiRPCProtocol.swift`
- Create: `Sources/VibeBarCore/PiRPCClient.swift`
- Create: `Sources/VibeBarCore/PiManagedSessionAdapter.swift`
- Create: `Tests/VibeBarCoreTests/PiRPCClientTests.swift`
- Modify: `Sources/VibeBarCore/CLISettingsConfiguration.swift`
- Modify: `Sources/VibeBarApp/CLISettingsView.swift`
- Modify: `Sources/VibeBarApp/AppModel.swift`
- Modify: `Sources/VibeBarApp/InteractionActionHandler.swift`

**Step 1: Write protocol tests for Pi and OMP separately**

Cover `ready`/protocol negotiation when present, `get_state`, `agent_start`, `agent_settled`, queue/retry/compaction, `extension_ui_request/response`, cancellation, chunk/frame validation for OMP protocol v2, and incompatible versions.

**Step 2: Implement shared transport with product-specific protocol adapters**

Do not assume Pi and OMP protocols are identical. Share request correlation and process lifecycle only. Use `agent_settled`, not `agent_end`, as the stable idle signal.

**Step 3: Expose capabilities**

Managed RPC sessions may expose question/permission reply only when an extension UI request is active. Existing extension sessions remain realtime-monitoring only.

**Step 4: Verify**

Run Pi extension tests, `swift test --filter PiRPCClientTests`, full `swift test`, and `swift build`.

Expected: PASS.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `feat(pi): add managed RPC sessions`

### Task 18: Add explicit Aider and process-only degradation

**Files:**
- Modify: `Sources/VibeBarCore/AgentCapabilities.swift`
- Modify: `Sources/VibeBarCore/CLISettingsConfiguration.swift`
- Modify: `Sources/VibeBarApp/CLISettingsView.swift`
- Modify: `README.md`
- Modify: `README_zh.md`
- Modify: `Tests/VibeBarCoreTests/CLISettingsConfigurationTests.swift`
- Modify: `Tests/VibeBarAppTests/SessionDisplayFormatterTests.swift`

**Step 1: Write capability and copy tests**

Assert Aider and any process-only tool expose liveness with no realtime/interaction capabilities. Ensure settings text says completion notification or process discovery, not precise runtime state.

**Step 2: Implement explicit degradation**

Keep optional Aider `--notifications-command` integration separate from state and label it completion-only. Do not add transcript/PTY prompt parsing.

**Step 3: Verify**

Run focused configuration/presentation tests, full `swift test`, and `swift build`.

Expected: PASS.

**Step 4: Suggested checkpoint**

Suggested commit if explicitly requested: `docs(aider): clarify monitoring capability limits`

### Task 19: Complete Copilot and Claude SDK packaging decision before implementation

**Files:**
- Create: `docs/adr/0001-managed-agent-sidecar-runtime.md`
- Modify only after decision: packaging scripts, component version manifest, settings capability registry

**Step 1: Build two disposable protocol spikes outside production targets**

Evaluate:

- direct Swift JSON-RPC to Copilot CLI server / ACP;
- a bundled or system Node/Python sidecar for Claude Agent SDK;
- binary size, code signing, update cadence, authentication inheritance, crash isolation, and offline startup;
- version/capability negotiation and pending-request recovery.

Do not ship the spike or add a production dependency.

**Step 2: Write the ADR**

The ADR must select one of:

1. no sidecar, attached hooks only;
2. direct provider protocol from Swift;
3. bundled sidecar with pinned runtime;
4. optional user-installed sidecar.

Record why Claude SDK and Copilot SDK may require different decisions.

**Step 3: Require explicit product approval**

Do not proceed to production adapter work until the dependency, packaging, and managed-session UX are approved. This is a deliberate architecture gate, not an unfinished implementation step.

**Step 4: Suggested checkpoint**

Suggested commit if explicitly requested: `docs: decide managed agent sidecar runtime`

## Phase 7: System Validation And Rollout

### Task 20: Add cross-provider contract fixtures

**Files:**
- Create: `Tests/Fixtures/AgentProtocols/`
- Create: `Tests/VibeBarCoreTests/AgentAdapterContractTests.swift`
- Modify: provider adapter tests created above

**Step 1: Store sanitized provider frames**

Add version-labelled fixtures for Claude hooks, Codex hooks/app-server, Gemini hooks/ACP, OpenCode SSE/HTTP, Pi RPC, and OMP RPC. Remove prompts, paths, tokens, credentials, and machine identifiers.

**Step 2: Define common adapter assertions**

Every adapter must prove:

- stable provider session identity;
- status/evidence/confidence mapping;
- capabilities;
- duplicate-event idempotency;
- disconnect and timeout behavior;
- interaction request identity and resolution;
- unknown-field tolerant decoding.

**Step 3: Run contracts**

Run: `swift test --filter AgentAdapterContractTests`

Expected: PASS for every enabled stable adapter.

### Task 21: Add diagnostics without exposing sensitive payloads

**Files:**
- Modify: `Sources/VibeBarCore/EnergyDiagnostics.swift` or create a narrowly named status diagnostics type
- Modify: `Sources/VibeBarApp/AppModel.swift`
- Modify: relevant settings diagnostics UI
- Create or modify diagnostics tests

**Step 1: Define bounded diagnostic counters**

Track counts/timestamps only:

- adapter connected/disconnected;
- unknown event type;
- stale reliable state corrected;
- weaker status rejected;
- interaction expired/duplicate;
- protocol capability disabled.

Never log prompts, tool inputs, answers, auth headers, or raw environment values.

**Step 2: Add tests and implementation**

Use an in-memory diagnostics sink in tests. Ensure diagnostics failures cannot affect detection.

**Step 3: Verify privacy behavior**

Search produced test logs for fixture prompt/auth markers and assert none are emitted.

### Task 22: Execute staged acceptance and update documentation

**Files:**
- Modify: `README.md`
- Modify: `README_zh.md`
- Modify: `README_ja.md`
- Modify: `README_ko.md`
- Modify: `AGENTS.md`
- Modify: release notes when a release is explicitly requested

**Step 1: Document the support matrix**

For each tool and mode, document:

```text
attached monitoring
managed sessions
status confidence
permission reply
question reply
fallback behavior
required provider version
experimental flags
```

**Step 2: Run automated validation**

Run:

```bash
swift test
swift build
node --test plugins/opencode-vibebar-plugin/index.test.js
node --test plugins/pi-vibebar-extension/runtime.test.js
```

Run the Claude plugin's repository test command and any adapter-specific commands added in prior tasks.

Expected: PASS.

**Step 3: Run manual matrix**

Test every supported tool in attached mode. Test OpenCode, Codex, Gemini, and Pi-family managed modes where implemented. Include provider restart, VibeBar agent restart, app restart, sleep/wake, terminal close, two simultaneous sessions in the same cwd, tmux/zellij, and expired interactions.

**Step 4: Roll out behind feature flags**

- Phase 1 and evidence display can default on after regression acceptance.
- OpenCode SSE may default on after one stable release cycle.
- Codex app-server, Gemini ACP, and Pi RPC begin opt-in.
- Promote each managed adapter only after unknown-event and disconnect diagnostics remain within the agreed threshold.

**Step 5: Suggested checkpoint**

Suggested commit if explicitly requested: `docs: publish agent integration capability matrix`

## Completion Criteria

- Transcript and process sources never create `awaitingInput`.
- Process CPU does not directly determine presentation state.
- Status authority is selected by evidence and freshness, not metadata richness.
- Existing persisted sessions decode after model migration.
- UI distinguishes inferred/unknown state and hides unsupported controls.
- OpenCode HTTP/SSE is reconnectable and reconciles pending lists.
- Managed Codex app-server handles status and approvals by provider request ID.
- Gemini ACP handles permissions but does not claim `ask_user` support.
- Pi/OMP managed RPC uses provider-specific protocol negotiation and `agent_settled`.
- Aider remains explicitly process/completion-only.
- Claude/Copilot SDK production work is blocked on an explicit sidecar ADR.
- All focused tests, plugin tests, full `swift test`, and `swift build` pass for each released phase.
