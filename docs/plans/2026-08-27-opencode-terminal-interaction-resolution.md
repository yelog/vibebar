# OpenCode Terminal Interaction Resolution Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Clear stale OpenCode waiting interactions when the same terminal session has demonstrably continued and completed.

**Architecture:** Keep the fix inside the OpenCode plugin, where OpenCode request IDs and session IDs are both available. Resolve only queued interactions associated with the completed session, reuse the existing idempotent acknowledgement path, and preserve strict handling for replies initiated from VibeBar.

**Tech Stack:** JavaScript ES modules, Node.js test runner, Swift agent protocol

---

### Task 1: Add Terminal Resolution Tests

**Files:**
- Modify: `plugins/opencode-vibebar-plugin/index.test.js`

**Step 1: Write the failing same-session completion test**

Create a pending `question.asked`, then deliver an assistant `message.updated` with the same `sessionID` and `finish: "stop"`. Assert that the plugin sends one ack-only interaction response and emits `idle`.

**Step 2: Write the cross-session isolation test**

Create a pending question for session A, then deliver a terminal assistant completion for session B. Assert that no acknowledgement is sent and the plugin remains waiting.

**Step 3: Run the focused tests and verify they fail**

Run: `node --test plugins/opencode-vibebar-plugin/index.test.js`

Expected: the new same-session resolution assertion fails because the interaction remains queued.

### Task 2: Implement Session-Scoped Resolution

**Files:**
- Modify: `plugins/opencode-vibebar-plugin/index.js:380-465`
- Modify: `plugins/opencode-vibebar-plugin/index.js:646-739`
- Modify: `plugins/opencode-vibebar-plugin/index.js:821-841`

**Step 1: Add an interaction session-ID accessor**

Read `interaction.transport_context.opencode_session_id` and use it to match queued interactions to OpenCode events.

**Step 2: Add a session-scoped resolver**

Resolve active and queued interactions whose OpenCode session ID matches the event session ID. Reuse `markInteractionResolved` and `acknowledgeResolvedInteraction` so duplicate paths remain harmless.

**Step 3: Resolve on terminal assistant completion**

For an assistant `message.updated` with a non-`tool-calls` finish, first resolve matching external interactions, then emit `idle` if no interactions remain. Preserve waiting when unmatched interactions remain.

**Step 4: Run plugin tests**

Run: `node --test plugins/opencode-vibebar-plugin/index.test.js`

Expected: all plugin tests pass.

### Task 3: Verify Regression Safety

**Files:**
- Verify: `plugins/opencode-vibebar-plugin/index.js`
- Verify: `plugins/opencode-vibebar-plugin/index.test.js`

**Step 1: Run the Swift interaction tests**

Run: `swift test --filter Interaction`

Expected: all matching tests pass.

**Step 2: Build all Swift targets**

Run: `swift build`

Expected: build succeeds.

**Step 3: Review the final diff**

Run: `git diff --check`

Expected: no whitespace errors.
