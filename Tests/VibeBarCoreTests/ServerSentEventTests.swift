import Foundation
import Testing
@testable import VibeBarCore

@Test func serverSentEventParserBuildsEventFromFields() {
    var parser = ServerSentEventParser()
    let events = parser.append(Data("id: 42\nevent: session.status\ndata: {\"type\":\"busy\"}\n\n".utf8))

    #expect(events == [
        ServerSentEvent(id: "42", event: "session.status", data: "{\"type\":\"busy\"}")
    ])
}

@Test func serverSentEventParserHandlesSplitLinesAndMultilineData() {
    var parser = ServerSentEventParser()
    #expect(parser.append(Data("event: message\ndata: first\nda".utf8)).isEmpty)
    let events = parser.append(Data("ta: second\n\n".utf8))

    #expect(events == [ServerSentEvent(event: "message", data: "first\nsecond")])
}

@Test func serverSentEventParserIgnoresCommentsAndRetryFields() {
    var parser = ServerSentEventParser()
    let events = parser.append(Data(": heartbeat\nretry: 1000\ndata: ok\n\n".utf8))

    #expect(events == [ServerSentEvent(data: "ok")])
}

@Test func serverSentEventParserFlushesFinalEventWithoutBlankLine() {
    var parser = ServerSentEventParser()
    #expect(parser.append(Data("data: final".utf8)).isEmpty)
    #expect(parser.finish() == ServerSentEvent(data: "final"))
}

@Test func serverSentEventParserDropsOversizedFrames() {
    var parser = ServerSentEventParser(maxBufferSize: 4)
    #expect(parser.append(Data("data: too-large".utf8)).isEmpty)
    #expect(parser.finish() == nil)
}
