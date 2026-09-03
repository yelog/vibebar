import Foundation
import Testing
@testable import VibeBarCore

@Test func geminiACPFrameDecoderHandlesPermissionRequest() throws {
    var decoder = GeminiACPFrameDecoder()
    let messages = decoder.append(Data("{\"id\":4,\"method\":\"session/requestPermission\",\"params\":{\"sessionId\":\"sess-1\",\"options\":[{\"optionId\":\"allow-once\",\"name\":\"Allow once\"}]}}\n".utf8))
    guard case .request(let request) = try #require(messages.first) else {
        Issue.record("expected server request")
        return
    }
    #expect(request.id == 4)
    #expect(request.method == "session/requestPermission")
}

@Test func geminiManagedAdapterPreservesDynamicPermissionOptionID() throws {
    let request = GeminiACPRequest(
        method: "session/requestPermission",
        id: 5,
        params: Data(#"{"sessionId":"sess-2","options":[{"optionId":"proceed_always_tool","name":"Always allow this tool"}]}"#.utf8)
    )
    let interaction = try #require(GeminiManagedSessionAdapter.interaction(from: request))
    #expect(interaction.options.first?.id == "proceed_always_tool")
    #expect(interaction.transportContext["rpc_request_id"] == "5")
}
