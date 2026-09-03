# OpenCode Terminal Interaction Resolution Design

**Date:** 2026-08-27

**Status:** Confirmed

## Problem

OpenCode questions can be answered either in VibeBar or directly in the OpenCode terminal. The VibeBar plugin currently keeps a local interaction queued until its VibeBar reply path succeeds or it receives `question.replied` / `question.rejected`.

When a user answers in the terminal and OpenCode does not deliver the expected resolution event to the plugin, later `session.status`, `session.idle`, and terminal assistant messages are deliberately suppressed while the stale interaction remains queued. The plugin heartbeat therefore persists `awaiting_input` indefinitely even though the OpenCode session has continued and completed.

The process/SQLite fallback cannot always correct this. Multiple OpenCode processes may share one working directory without explicit `--session` arguments, so VibeBar cannot safely associate the completed SQLite session with the waiting process.

## Decision

Treat terminal assistant completion for the same OpenCode session as authoritative evidence that its pending interaction was resolved outside VibeBar.

The plugin will:

1. Track the OpenCode session ID associated with each queued interaction.
2. Ignore resolution evidence belonging to another OpenCode session hosted by the same plugin runtime.
3. When a same-session assistant message has a terminal `finish` other than `tool-calls`, resolve queued interactions for that OpenCode session.
4. Send idempotent acknowledgement messages to VibeBar so the agent removes persisted interactions and clears `pendingInteractionID`.
5. Publish the real terminal state (`idle`) after resolution.

The existing VibeBar reply behavior remains strict. A reply initiated in VibeBar must still be accepted by OpenCode, or confirmed by `question.replied` / `question.rejected`, before the interaction is cleared.

## Event Flow

```text
question.asked for session A
  -> plugin queues interaction for session A
  -> VibeBar displays awaiting_input
  -> user answers directly in OpenCode terminal
  -> assistant message for session A completes with finish=stop
  -> plugin resolves session A interaction locally
  -> plugin sends ack-only interaction_response to agent
  -> agent deletes persisted interaction
  -> plugin emits idle
  -> VibeBar clears waiting state
```

A terminal completion for session B must not resolve an interaction belonging to session A.

## Error Handling

Acknowledgements are idempotent. If `question.replied`, the reply Promise, and terminal completion race, the existing resolved interaction set ensures only the first path performs state cleanup.

If a VibeBar-originated reply fails and no terminal completion occurs, the interaction remains queued and the session remains `awaiting_input`.

## Verification

Automated tests cover:

- same-session terminal completion resolves a pending question and emits `idle`;
- completion from another session does not resolve the pending question;
- assistant `finish=tool-calls` does not resolve the interaction;
- existing VibeBar reply failure behavior remains waiting;
- existing `question.replied` race remains idempotent.
