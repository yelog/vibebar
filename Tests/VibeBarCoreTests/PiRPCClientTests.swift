import Foundation
import Testing
@testable import VibeBarCore

@Test func piRPCProtocolReadsStateAndUsesSettledSignal() throws {
    let data = Data(#"{"data":{"sessionId":"sess-1","isStreaming":true,"isCompacting":false,"queuedMessageCount":2}}"#.utf8)
    let state = try #require(PiRPCProtocol.state(from: data))
    #expect(state.status == .running)
    #expect(state.queuedMessageCount == 2)
    #expect(PiRPCProtocol.isSettledEvent("agent_settled", product: .pi))
    #expect(PiRPCProtocol.isSettledEvent("session_stop", product: .ohMyPi))
}

@Test func piManagedAdapterPreservesExtensionUIRequestID() throws {
    let data = Data(#"{"type":"extension_ui_request","id":"ui-1","method":"select","title":"选择方式","options":["快速","谨慎"]}"#.utf8)
    let interaction = try #require(PiManagedSessionAdapter.interaction(from: data, product: .pi))
    #expect(interaction.id == "pi-rpc-ui-1")
    #expect(interaction.options.map(\.label) == ["快速", "谨慎"])
    #expect(interaction.transportContext["rpc_request_id"] == "ui-1")
}
