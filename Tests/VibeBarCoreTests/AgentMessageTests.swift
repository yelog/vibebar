import Foundation
import Testing
@testable import VibeBarCore

private func makeMessageSession() -> SessionSnapshot {
    SessionSnapshot(
        id: "session-1",
        tool: .claudeCode,
        pid: 1001,
        parentPID: 1000,
        status: .running,
        source: .plugin,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
        statusSince: Date(timeIntervalSince1970: 1_700_000_040),
        cwd: "/tmp/project",
        command: ["claude"],
        notes: "note",
        title: "修复交互",
        currentTask: "等待用户确认",
        pendingInteractionID: "interaction-1"
    )
}

private func makePendingInteraction() -> PendingInteraction {
    PendingInteraction(
        id: "interaction-1",
        sessionID: "session-1",
        tool: .claudeCode,
        kind: .permission,
        title: "需要确认",
        message: "允许执行命令吗？",
        options: [
            InteractionOption(id: "allow", label: "允许"),
            InteractionOption(id: "deny", label: "拒绝"),
        ],
        requestedAt: Date(timeIntervalSince1970: 1_700_000_120),
        expiresAt: Date(timeIntervalSince1970: 1_700_000_180),
        transportContext: ["request_token": "abc123"]
    )
}

private func makeStructuredQuestionInteraction() -> PendingInteraction {
    PendingInteraction(
        id: "interaction-codex-question",
        sessionID: "plugin-codex-hook-sess-1",
        tool: .codex,
        kind: .question,
        title: "需要用户回答",
        message: "请回答以下问题",
        options: [],
        prompts: [
            InteractionPrompt(
                id: "工作模式",
                title: "你希望我接下来以哪种方式协作？",
                options: [
                    InteractionOption(id: "direct", label: "直接执行"),
                    InteractionOption(id: "plan", label: "先给方案"),
                ],
                allowsFreeText: false,
                allowsMultipleSelection: false
            ),
            InteractionPrompt(
                id: "补充要求",
                title: "还有其他约束吗？",
                options: [],
                allowsFreeText: true,
                allowsMultipleSelection: false,
                metadata: ["placeholder": "可留空"]
            ),
        ],
        allowsFreeText: false,
        requestedAt: Date(timeIntervalSince1970: 1_700_000_000),
        transportContext: ["hook_event_name": "PermissionRequest"]
    )
}

@Test func sessionSnapshotCodablePreservesCurrentTaskAndPendingInteraction() throws {
    let original = makeMessageSession()

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let data = try encoder.encode(original)

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(SessionSnapshot.self, from: data)

    #expect(decoded.currentTask == "等待用户确认")
    #expect(decoded.pendingInteractionID == "interaction-1")
    #expect(decoded.statusSince == Date(timeIntervalSince1970: 1_700_000_040))
}

@Test func sessionSnapshotCodablePreservesStatusEvidence() throws {
    let original = SessionSnapshot(
        id: "evidence-session",
        tool: .opencode,
        pid: 1,
        status: .idle,
        source: .sessionFile,
        statusConfidence: .reliable,
        statusEvidence: .providerProtocol,
        startedAt: Date(timeIntervalSince1970: 100),
        updatedAt: Date(timeIntervalSince1970: 200),
        command: ["opencode"]
    )

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let data = try encoder.encode(original)
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(SessionSnapshot.self, from: data)

    #expect(decoded.statusConfidence == .reliable)
    #expect(decoded.statusEvidence == .providerProtocol)
}

@Test func sessionSnapshotCodablePreservesCapabilities() throws {
    let original = SessionSnapshot(
        id: "capability-session",
        tool: .opencode,
        pid: 2,
        status: .running,
        source: .plugin,
        capabilities: [.realtimeStatus, .questionReply],
        startedAt: Date(timeIntervalSince1970: 100),
        updatedAt: Date(timeIntervalSince1970: 200),
        command: ["opencode"]
    )

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let data = try encoder.encode(original)
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(SessionSnapshot.self, from: data)

    #expect(decoded.capabilities == original.capabilities)
}

@Test func sessionSnapshotDecodesLegacyPayloadWithoutStatusEvidence() throws {
    let payload = """
    {
      "id": "legacy-session",
      "tool": "claude-code",
      "pid": 9,
      "parentPID": null,
      "status": "idle",
      "source": "process_scan",
      "startedAt": "2023-11-14T22:13:20Z",
      "updatedAt": "2023-11-14T22:13:30Z",
      "statusSince": null,
      "idleSince": null,
      "lastOutputAt": null,
      "lastInputAt": null,
      "cwd": "/tmp/project",
      "command": ["claude"],
      "notes": null,
      "title": null,
      "titleSource": null,
      "currentTask": null,
      "lastUserMessage": null,
      "runningSummary": null,
      "pendingInteractionID": null,
      "terminalContext": null
    }
    """

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(SessionSnapshot.self, from: Data(payload.utf8))

    #expect(decoded.statusConfidence == .unknown)
    #expect(decoded.statusEvidence == .processLiveness)
}

@Test func sessionSnapshotCurrentStatusSinceFallsBackToStateSpecificAnchor() {
    let explicit = SessionSnapshot(
        id: "running-explicit",
        tool: .codex,
        pid: 1,
        status: .running,
        source: .plugin,
        startedAt: Date(timeIntervalSince1970: 100),
        updatedAt: Date(timeIntervalSince1970: 200),
        statusSince: Date(timeIntervalSince1970: 160),
        command: ["codex"]
    )
    let idle = SessionSnapshot(
        id: "idle-fallback",
        tool: .codex,
        pid: 2,
        status: .idle,
        source: .plugin,
        startedAt: Date(timeIntervalSince1970: 100),
        updatedAt: Date(timeIntervalSince1970: 200),
        idleSince: Date(timeIntervalSince1970: 150),
        command: ["codex"]
    )
    let awaiting = SessionSnapshot(
        id: "awaiting-fallback",
        tool: .codex,
        pid: 3,
        status: .awaitingInput,
        source: .plugin,
        startedAt: Date(timeIntervalSince1970: 100),
        updatedAt: Date(timeIntervalSince1970: 200),
        lastInputAt: Date(timeIntervalSince1970: 170),
        command: ["codex"]
    )
    let unknown = SessionSnapshot(
        id: "unknown-fallback",
        tool: .codex,
        pid: 4,
        status: .unknown,
        source: .plugin,
        startedAt: Date(timeIntervalSince1970: 100),
        updatedAt: Date(timeIntervalSince1970: 200),
        command: ["codex"]
    )

    #expect(explicit.currentStatusSince == Date(timeIntervalSince1970: 160))
    #expect(idle.currentStatusSince == Date(timeIntervalSince1970: 150))
    #expect(awaiting.currentStatusSince == Date(timeIntervalSince1970: 170))
    #expect(unknown.currentStatusSince == Date(timeIntervalSince1970: 100))
}

@Test func pendingInteractionCodablePreservesOptionsAndContext() throws {
    let original = makePendingInteraction()

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let data = try encoder.encode(original)

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(PendingInteraction.self, from: data)

    #expect(decoded.sessionID == "session-1")
    #expect(decoded.options.count == 2)
    #expect(decoded.options[0].label == "允许")
    #expect(decoded.transportContext["request_token"] == "abc123")
}

@Test func pendingInteractionCodablePreservesStructuredPrompts() throws {
    let original = makeStructuredQuestionInteraction()

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let data = try encoder.encode(original)

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(PendingInteraction.self, from: data)

    #expect(decoded.kind == .question)
    #expect(decoded.prompts.count == 2)
    #expect(decoded.prompts[0].id == "工作模式")
    #expect(decoded.prompts[0].title == "你希望我接下来以哪种方式协作？")
    #expect(decoded.prompts[0].options.map(\.id) == ["direct", "plan"])
    #expect(decoded.prompts[0].allowsFreeText == false)
    #expect(decoded.prompts[0].allowsMultipleSelection == false)
    #expect(decoded.prompts[1].allowsFreeText)
    #expect(decoded.prompts[1].metadata["placeholder"] == "可留空")
}

@Test func pendingInteractionCodableBackfillsMissingPromptsForLegacyPayload() throws {
    let payload = """
    {
      "id": "interaction-legacy",
      "session_id": "session-legacy",
      "tool": "codex",
      "kind": "plan_review",
      "title": "计划审查",
      "message": "是否继续执行？",
      "options": [],
      "allows_free_text": true,
      "requested_at": "2023-11-14T22:13:20Z",
      "transport_context": {
        "hook_event_name": "PlanReview"
      }
    }
    """

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(PendingInteraction.self, from: Data(payload.utf8))

    #expect(decoded.kind == .planReview)
    #expect(decoded.prompts.isEmpty)
    #expect(decoded.displayOptions.isEmpty)
}

@Test func interactionDecisionSupportsAllowDenySelectAndText() {
    let allow = InteractionDecision(behavior: .allow)
    let deny = InteractionDecision(behavior: .deny)
    let select = InteractionDecision(behavior: .select, optionID: "allow")
    let text = InteractionDecision(behavior: .text, text: "继续执行")

    #expect(allow.behavior == .allow)
    #expect(deny.behavior == .deny)
    #expect(select.optionID == "allow")
    #expect(text.text == "继续执行")
}

@Test func pendingInteractionSynthesizesLegacyOpenCodePermissionOptions() {
    let interaction = PendingInteraction(
        id: "interaction-opencode",
        sessionID: "session-opencode",
        tool: .opencode,
        kind: .permission,
        message: "允许访问目录吗？",
        requestedAt: Date(timeIntervalSince1970: 1_700_000_200),
        transportContext: [
            "source": "opencode-plugin",
            "request_kind": "permission",
            "opencode_request_id": "per_123",
        ]
    )

    #expect(interaction.isLegacyOpenCodePermission)
    #expect(interaction.displayOptions.map(\.id) == ["once", "always", "reject"])
}

@Test func agentEnvelopeDecodesEventRequestAndResponse() throws {
    let event = AgentEvent(
        source: .claudePlugin,
        tool: .claudeCode,
        sessionID: "session-1",
        eventType: "status_changed",
        status: .running,
        timestamp: Date(timeIntervalSince1970: 1_700_000_000)
    )
    let request = makePendingInteraction()
    let response = AgentInteractionResponse(
        requestID: request.id,
        decision: InteractionDecision(behavior: .allow)
    )

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601

    let eventData = try encoder.encode(AgentEnvelope(kind: .event, event: event))
    let requestData = try encoder.encode(AgentEnvelope(kind: .interactionRequest, request: request))
    let responseData = try encoder.encode(AgentEnvelope(kind: .interactionResponse, response: response))

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601

    let decodedEvent = try decoder.decode(AgentEnvelope.self, from: eventData)
    let decodedRequest = try decoder.decode(AgentEnvelope.self, from: requestData)
    let decodedResponse = try decoder.decode(AgentEnvelope.self, from: responseData)

    #expect(decodedEvent.kind == .event)
    #expect(decodedEvent.event?.sessionID == "session-1")
    #expect(decodedRequest.kind == .interactionRequest)
    #expect(decodedRequest.request?.id == "interaction-1")
    #expect(decodedResponse.kind == .interactionResponse)
    #expect(decodedResponse.response?.requestID == "interaction-1")
    #expect(decodedResponse.response?.decision?.behavior == .allow)
}

@Test func agentEnvelopeSupportsAckOnlyInteractionResponse() throws {
    let response = AgentInteractionResponse(requestID: "interaction-ack")

    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let data = try encoder.encode(AgentEnvelope(kind: .interactionResponse, response: response))

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try decoder.decode(AgentEnvelope.self, from: data)

    #expect(decoded.response?.requestID == "interaction-ack")
    #expect(decoded.response?.decision == nil)
}

@Test func piFamilyEventSourcesDecodeFromWirePayload() throws {
    let raw = """
    {
      "version": 1,
      "source": "pi-extension",
      "tool": "pi",
      "session_id": "abc123",
      "event_type": "status_changed",
      "status": "running",
      "pid": 4242,
      "parent_pid": 4241,
      "cwd": "/work/project",
      "command": ["pi"],
      "metadata": {
        "title": "Refactor auth",
        "last_user_message": "fix login",
        "current_task": "fix login",
        "running_summary": "editing auth file",
        "transcript_path": "/home/u/.pi/agent/sessions/x/abc123.jsonl"
      }
    }
    """
    let data = try #require(raw.data(using: .utf8))
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let event = try decoder.decode(AgentEvent.self, from: data)

    #expect(event.source == .piExtension)
    #expect(event.tool == .pi)
    #expect(event.sessionID == "abc123")
    #expect(event.status == .running)
    #expect(event.pid == 4242)
    #expect(event.parentPID == 4241)
    #expect(event.cwd == "/work/project")
    #expect(event.command == ["pi"])
    #expect(event.metadata["title"] == "Refactor auth")
    #expect(event.metadata["last_user_message"] == "fix login")
    #expect(event.metadata["current_task"] == "fix login")
    #expect(event.metadata["running_summary"] == "editing auth file")
    #expect(event.metadata["transcript_path"] == "/home/u/.pi/agent/sessions/x/abc123.jsonl")
}

@Test func ohMyPiEventSourceDecodesFromWirePayload() throws {
    let raw = """
    {
      "version": 1,
      "source": "oh-my-pi-extension",
      "tool": "oh-my-pi",
      "session_id": "def456",
      "event_type": "status_changed",
      "status": "idle",
      "command": ["omp"]
    }
    """
    let data = try #require(raw.data(using: .utf8))
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let event = try decoder.decode(AgentEvent.self, from: data)

    #expect(event.source == .ohMyPiExtension)
    #expect(event.tool == .ohMyPi)
    #expect(event.status == .idle)
    #expect(event.command == ["omp"])
}

@Test func piFamilyCompositeSessionIDsRemainDistinctAcrossProducts() {
    let pi = AgentEvent(source: .piExtension, tool: .pi, sessionID: "same-id", eventType: "x")
    let omp = AgentEvent(source: .ohMyPiExtension, tool: .ohMyPi, sessionID: "same-id", eventType: "x")

    #expect(pi.compositeSessionID == "plugin-pi-extension-same-id")
    #expect(omp.compositeSessionID == "plugin-oh-my-pi-extension-same-id")
    #expect(pi.compositeSessionID != omp.compositeSessionID)
}

@Test func unknownEventSourceDecodesToUnknown() throws {
    let raw = #"{"version":1,"source":"mystery-source","tool":"pi","session_id":"x","event_type":"y"}"#
    let data = try #require(raw.data(using: .utf8))
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let event = try decoder.decode(AgentEvent.self, from: data)

    #expect(event.source == .unknown)
}
