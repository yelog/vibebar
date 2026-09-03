import Foundation
import Testing
@testable import VibeBarCore

@Test func openCodeEventStreamFeedsParsedEventsToHandler() async throws {
    let received = EventCollector()
    let stream = OpenCodeEventStream(
        url: URL(string: "http://127.0.0.1:4096/event")!,
        eventHandler: { event in await received.append(event) }
    )

    await stream.feed(Data("event: server.connected\ndata: {}\n\n".utf8))

    #expect(await received.events == [ServerSentEvent(event: "server.connected", data: "{}")])
}

private actor EventCollector {
    private(set) var events: [ServerSentEvent] = []

    func append(_ event: ServerSentEvent) {
        events.append(event)
    }
}
