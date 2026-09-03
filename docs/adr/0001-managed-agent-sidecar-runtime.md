# ADR 0001: Managed Agent Sidecar Runtime

**Status:** Accepted

**Date:** 2026-08-28

## Context

Claude Agent SDK and Copilot SDK provide richer managed-session control than their independently launched CLI hooks. Both SDKs are maintained outside the Swift process and may require Node, Python, or a provider-pinned CLI runtime. Adding them directly to `VibeBarApp` would affect application size, code signing, startup, crash isolation, authentication inheritance, and update compatibility.

The provider protocols also evolve independently. A failed managed runtime must not prevent attached hook monitoring or process discovery from working.

## Decision

Do not add Claude Agent SDK or Copilot SDK as production dependencies in the current release line.

Keep the following stable paths:

- Claude attached monitoring and short synchronous interaction replies through official hooks.
- Copilot attached monitoring through official hooks and process liveness.
- Codex app-server, OpenCode HTTP/SSE, Gemini ACP, and Pi/OMP RPC as separately gated native protocol adapters.

Any Claude or Copilot fully managed session must first be implemented as an isolated sidecar or direct-protocol spike and pass a separate packaging review.

## Options Considered

### Direct Swift protocol implementation

Rejected for Claude SDK control messages because the SDK control wire protocol is not an independent public cross-language protocol. Potentially viable for Copilot only after its public server contract is pinned and contract-tested.

### Bundled sidecar

Deferred. This provides the strongest version control and process isolation, but requires bundling, signing, notarization, runtime updates, and a clear policy for provider credentials.

### System-installed sidecar

Deferred. This keeps the app small but creates environment and version drift that is especially risky for a menu-bar product expected to work without developer tooling.

### Hooks-only attached mode

Accepted for the current release. It has limited control semantics, but requires no extra runtime and accurately reflects the capabilities available for an independently launched CLI.

## Consequences

Positive:

- No new production runtime dependency.
- A sidecar crash cannot take down the menu-bar app.
- Attached-mode capability claims remain accurate.
- Provider-native adapters can be promoted independently.

Negative:

- Claude and Copilot do not receive full managed-session control yet.
- Hook-based interaction remains bounded by provider hook timeouts.
- A future managed mode needs a new packaging and update decision.

## Required Gate For Reconsideration

Before implementing production managed Claude or Copilot sessions, provide:

- a pinned protocol/runtime compatibility matrix;
- a signed and updateable runtime strategy;
- crash and cancellation isolation;
- credential and environment inheritance rules;
- pending-request recovery by provider request ID;
- fixture contract tests and manual restart tests;
- explicit UI distinction between attached and managed sessions.
