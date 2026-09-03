import Foundation

public struct ServerSentEvent: Sendable, Equatable {
    public let id: String?
    public let event: String?
    public let data: String

    public init(id: String? = nil, event: String? = nil, data: String) {
        self.id = id
        self.event = event
        self.data = data
    }
}

public struct ServerSentEventParser: Sendable {
    private var buffer = Data()
    private var eventID: String?
    private var eventName: String?
    private var eventData: [String] = []
    private let maxBufferSize: Int

    public init(maxBufferSize: Int = 1_048_576) {
        self.maxBufferSize = max(1, maxBufferSize)
    }

    public mutating func append(_ data: Data) -> [ServerSentEvent] {
        buffer.append(data)
        if buffer.count > maxBufferSize {
            resetCurrentEvent()
            buffer.removeAll(keepingCapacity: true)
            return []
        }

        var events: [ServerSentEvent] = []
        while let lineEnd = buffer.firstIndex(of: 0x0A) {
            let lineData = buffer[..<lineEnd]
            buffer.removeSubrange(...lineEnd)
            let line = String(decoding: lineData, as: UTF8.self)
                .trimmingSuffixCR()
            if line.isEmpty {
                if let event = finishEvent() {
                    events.append(event)
                }
                continue
            }
            guard !line.hasPrefix(":") else { continue }

            let separator = line.firstIndex(of: ":")
            let field = String(line[..<(separator ?? line.endIndex)])
            var value = separator.map { String(line[line.index(after: $0)...]) } ?? ""
            if value.first == " " {
                value.removeFirst()
            }

            switch field {
            case "id":
                eventID = value
            case "event":
                eventName = value
            case "data":
                eventData.append(value)
            case "retry":
                continue
            default:
                continue
            }
        }
        return events
    }

    public mutating func finish() -> ServerSentEvent? {
        guard !buffer.isEmpty else { return finishEvent() }
        let line = String(decoding: buffer, as: UTF8.self).trimmingSuffixCR()
        buffer.removeAll(keepingCapacity: true)
        if !line.isEmpty, !line.hasPrefix(":") {
            let separator = line.firstIndex(of: ":")
            let field = String(line[..<(separator ?? line.endIndex)])
            var value = separator.map { String(line[line.index(after: $0)...]) } ?? ""
            if value.first == " " { value.removeFirst() }
            switch field {
            case "id": eventID = value
            case "event": eventName = value
            case "data": eventData.append(value)
            default: break
            }
        }
        return finishEvent()
    }

    private mutating func finishEvent() -> ServerSentEvent? {
        guard !eventData.isEmpty else {
            resetCurrentEvent()
            return nil
        }
        let event = ServerSentEvent(
            id: eventID,
            event: eventName,
            data: eventData.joined(separator: "\n")
        )
        resetCurrentEvent()
        return event
    }

    private mutating func resetCurrentEvent() {
        eventID = nil
        eventName = nil
        eventData.removeAll(keepingCapacity: true)
    }
}

private extension String {
    func trimmingSuffixCR() -> String {
        hasSuffix("\r") ? String(dropLast()) : self
    }
}
