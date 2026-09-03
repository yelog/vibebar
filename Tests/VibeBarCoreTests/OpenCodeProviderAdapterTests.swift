import Foundation
import Testing
@testable import VibeBarCore

@Test func openCodeProviderAdapterMapsBusyAndIdleStatusEvents() {
    let busy = ServerSentEvent(
        event: "session.status",
        data: #"{"type":"session.status","properties":{"sessionID":"ses_1","status":{"type":"busy"}}}"#
    )
    let idle = ServerSentEvent(
        event: "session.idle",
        data: #"{"type":"session.idle","properties":{"sessionID":"ses_1"}}"#
    )
    let now = Date(timeIntervalSince1970: 100)

    #expect(OpenCodeProviderAdapter.state(from: busy, now: now)?.status == .running)
    #expect(OpenCodeProviderAdapter.state(from: idle, now: now)?.status == .idle)
}

@Test func openCodeProviderAdapterMapsTopLevelStatusPayload() {
    let event = ServerSentEvent(
        event: "session.status",
        data: #"{"type":"session.status","sessionID":"ses_2","status":"awaiting_input"}"#
    )

    #expect(OpenCodeProviderAdapter.state(from: event)?.status == .awaitingInput)
}

@Test func openCodeProviderAdapterReconcilesMissedPendingRequests() {
    let pending = Set(["permission-1", "question-1", "question-2"])
    let providerPending = Set(["question-1"])

    #expect(OpenCodeProviderAdapter.resolvedInteractionIDs(
        pendingIDs: pending,
        providerPendingIDs: providerPending
    ) == Set(["permission-1", "question-2"]))
}

@Test func openCodeProviderAdapterIgnoresUnrelatedEvents() {
    let event = ServerSentEvent(
        event: "message.updated",
        data: #"{"type":"message.updated","properties":{"sessionID":"ses_3"}}"#
    )

    #expect(OpenCodeProviderAdapter.state(from: event) == nil)
}
