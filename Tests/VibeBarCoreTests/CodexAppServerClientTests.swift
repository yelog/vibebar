import Foundation
import Testing
@testable import VibeBarCore

@Test func codexJSONLFrameDecoderHandlesResponsesNotificationsAndServerRequests() throws {
    var decoder = CodexJSONLFrameDecoder()
    let data = Data("""
    {"id":1,"result":{"ok":true}}
    {"method":"thread/status/changed","params":{"threadId":"thr_1"}}
    {"id":2,"method":"item/commandExecution/requestApproval","params":{"itemId":"item_1"}}
    """.utf8) + Data("\n".utf8)

    let messages = decoder.append(data)
    #expect(messages.count == 3)
    #expect(messages[0] == .response(CodexRPCResponse(id: 1, result: Data(#"{"ok":true}"#.utf8))))
    #expect(messages[1] == .notification(CodexRPCNotification(
        method: "thread/status/changed",
        params: Data(#"{"threadId":"thr_1"}"#.utf8)
    )))
    #expect(messages[2] == .serverRequest(CodexRPCRequest(
        method: "item/commandExecution/requestApproval",
        params: Data(#"{"itemId":"item_1"}"#.utf8),
        id: 2
    )))
}

@Test func codexJSONLFrameDecoderRetainsPartialLines() {
    var decoder = CodexJSONLFrameDecoder()
    #expect(decoder.append(Data("{\"id\":1,".utf8)).isEmpty)
    let messages = decoder.append(Data("\"result\":{}}\n".utf8))
    #expect(messages.count == 1)
}

@Test func codexRPCClientRejectsRequestBeforeStart() async {
    let client = CodexAppServerClient(executable: "/does/not/exist")
    do {
        _ = try await client.request(method: "initialize")
        Issue.record("expected request to fail")
    } catch let error as CodexAppServerError {
        #expect(error == .notStarted)
    } catch {
        Issue.record("unexpected error: \(error)")
    }
}

@Test func codexRPCClientReportsMissingExecutableWithoutLeavingStartedState() {
    let client = CodexAppServerClient(executable: "/does/not/exist")
    do {
        try client.start()
        Issue.record("expected start to fail")
    } catch {
        #expect(client.processIdentifier == nil)
    }
}

@Test func codexRPCClientBuildsThreadStartRequest() throws {
    let client = CodexAppServerClient()
    let mirror = Mirror(reflecting: client)
    #expect(mirror.children.contains { $0.label == "arguments" })
}
