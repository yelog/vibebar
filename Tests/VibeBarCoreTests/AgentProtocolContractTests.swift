import Foundation
import Testing
@testable import VibeBarCore

@Test func allStableProviderStateAdaptersUseKnownEvidence() {
    let openCode = OpenCodeProviderAdapter.state(
        from: ServerSentEvent(
            event: "session.status",
            data: #"{"type":"session.status","properties":{"sessionID":"oc-1","status":{"type":"idle"}}}"#
        )
    )
    let codex = CodexManagedSessionAdapter.sessionState(
        from: CodexRPCNotification(
            method: "thread/status/changed",
            params: Data(#"{"threadId":"cx-1","status":{"type":"idle"}}"#.utf8)
        )
    )

    #expect(openCode?.status == .idle)
    #expect(codex?.status == .idle)
    #expect(codex?.statusConfidence == .reliable)
    #expect(codex?.statusEvidence == .providerProtocol)
}

@Test func unknownOpenCodeEventCanBeDiagnosedWithoutRetainingPayload() {
    let diagnostics = AgentStatusDiagnostics()
    let event = ServerSentEvent(event: "future.event", data: "sensitive payload")
    #expect(OpenCodeProviderAdapter.state(from: event) == nil)
    OpenCodeProviderAdapter.recordUnknownEvent(event, diagnostics: diagnostics)
    #expect(diagnostics.count(for: .unknownEvent) == 1)
}
