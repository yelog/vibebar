import Foundation
import Testing
@testable import VibeBarCore

@Test func providerAdaptersPreserveReliableEvidence() throws {
    let openCode = OpenCodeProviderAdapter.state(
        from: ServerSentEvent(
            event: "session.status",
            data: #"{"type":"session.status","properties":{"sessionID":"ses_contract","status":{"type":"busy"}}}"#
        ),
        now: Date(timeIntervalSince1970: 100)
    )
    #expect(openCode?.status == .running)

    let codex = CodexManagedSessionAdapter.sessionState(
        from: CodexRPCNotification(
            method: "thread/status/changed",
            params: Data(#"{"threadId":"thr_contract","status":{"type":"active"}}"#.utf8)
        ),
        now: Date(timeIntervalSince1970: 100)
    )
    #expect(codex?.statusConfidence == .reliable)
    #expect(codex?.statusEvidence == .providerProtocol)

    let pi = SessionSnapshot(
        id: "pi-contract",
        tool: .pi,
        pid: 1,
        status: .running,
        source: .plugin,
        statusConfidence: .reliable,
        statusEvidence: .runtimeEvent,
        startedAt: Date(timeIntervalSince1970: 100),
        updatedAt: Date(timeIntervalSince1970: 100),
        command: ["pi"]
    )
    #expect(pi.statusConfidence == .reliable)
    #expect(pi.statusEvidence == .runtimeEvent)
}

@Test func processOnlyInteractionHasNoReplyCapability() {
    let interaction = PendingInteraction(
        id: "aider-interaction",
        sessionID: "aider-session",
        tool: .aider,
        kind: .permission,
        message: "确认",
        requestedAt: Date(),
        transportContext: ["source": "process-scan"]
    )

    #expect(!AgentCapabilityResolver.canReply(to: interaction))
}

@Test func providerRequestIDsRemainStableForInteractionAdapters() throws {
    let request = CodexRPCRequest(
        method: "item/fileChange/requestApproval",
        params: Data(#"{"threadId":"thr_contract","reason":"修改文件"}"#.utf8),
        id: 42
    )
    let interaction = try #require(CodexManagedSessionAdapter.interaction(from: request))
    #expect(interaction.transportContext["rpc_request_id"] == "42")
}

@Test func statusDiagnosticsNeverStoresProviderPayloads() {
    let diagnostics = AgentStatusDiagnostics()
    diagnostics.record(.adapterConnected)
    diagnostics.record(.unknownEvent)
    diagnostics.record(.unknownEvent)

    #expect(diagnostics.count(for: .adapterConnected) == 1)
    #expect(diagnostics.count(for: .unknownEvent) == 2)
    diagnostics.reset()
    #expect(diagnostics.count(for: .unknownEvent) == 0)
}
