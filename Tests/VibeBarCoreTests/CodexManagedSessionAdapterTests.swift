import Foundation
import Testing
@testable import VibeBarCore

@Test func codexManagedAdapterMapsThreadStatuses() {
    let active = CodexRPCNotification(
        method: "thread/status/changed",
        params: Data(#"{"threadId":"thr_1","status":{"type":"active"}}"#.utf8)
    )
    let approval = CodexRPCNotification(
        method: "thread/status/changed",
        params: Data(#"{"threadId":"thr_1","status":{"type":"active","activeFlags":["waitingOnApproval"]}}"#.utf8)
    )
    let idle = CodexRPCNotification(
        method: "thread/status/changed",
        params: Data(#"{"threadId":"thr_1","status":{"type":"idle"}}"#.utf8)
    )
    let unloaded = CodexRPCNotification(
        method: "thread/status/changed",
        params: Data(#"{"threadId":"thr_1","status":{"type":"notLoaded"}}"#.utf8)
    )

    #expect(CodexManagedSessionAdapter.sessionState(from: active)?.status == .running)
    #expect(CodexManagedSessionAdapter.sessionState(from: approval)?.status == .awaitingInput)
    #expect(CodexManagedSessionAdapter.sessionState(from: idle)?.status == .idle)
    #expect(CodexManagedSessionAdapter.sessionState(from: unloaded)?.status == .unknown)
}

@Test func codexManagedAdapterBuildsPermissionInteractionWithRPCRequestID() throws {
    let request = CodexRPCRequest(
        method: "item/commandExecution/requestApproval",
        params: Data(#"{"threadId":"thr_2","command":"git status","availableDecisions":["accept","decline"]}"#.utf8),
        id: 7
    )

    let interaction = try #require(CodexManagedSessionAdapter.interaction(from: request))
    #expect(interaction.id == "codex-request-7")
    #expect(interaction.sessionID == "codex-app-server-thr_2")
    #expect(interaction.kind == .permission)
    #expect(interaction.options.map(\.id) == ["accept", "decline"])
    #expect(interaction.transportContext["rpc_request_id"] == "7")
}

@Test func codexManagedAdapterBuildsQuestionInteraction() throws {
    let request = CodexRPCRequest(
        method: "tool/requestUserInput",
        params: Data(#"{"threadId":"thr_3","questions":[{"question":"方式？","options":[{"label":"快速"},{"label":"谨慎"}]}]}"#.utf8),
        id: 8
    )

    let interaction = try #require(CodexManagedSessionAdapter.interaction(from: request))
    #expect(interaction.kind == .question)
    #expect(interaction.options.map(\.label) == ["快速", "谨慎"])
}
