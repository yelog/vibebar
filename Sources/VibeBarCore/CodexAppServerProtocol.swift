import Foundation

public struct CodexRPCRequest: Codable, Sendable, Equatable {
    public let method: String
    public let params: Data?
    public let id: Int?

    public init(method: String, params: Data? = nil, id: Int? = nil) {
        self.method = method
        self.params = params
        self.id = id
    }
}

public struct CodexRPCResponse: Sendable, Equatable {
    public let id: Int
    public let result: Data?
    public let error: Data?

    public init(id: Int, result: Data? = nil, error: Data? = nil) {
        self.id = id
        self.result = result
        self.error = error
    }
}

public struct CodexRPCNotification: Sendable, Equatable {
    public let method: String
    public let params: Data?

    public init(method: String, params: Data? = nil) {
        self.method = method
        self.params = params
    }
}

public enum CodexRPCMessage: Sendable, Equatable {
    case response(CodexRPCResponse)
    case notification(CodexRPCNotification)
    case serverRequest(CodexRPCRequest)
}

public enum CodexRPCMessageDecoder {
    public static func decode(_ data: Data) -> CodexRPCMessage? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }

        let id = (object["id"] as? NSNumber)?.intValue
        let method = object["method"] as? String
        let params = jsonData(object["params"])

        if let id, let method {
            return .serverRequest(CodexRPCRequest(method: method, params: params, id: id))
        }
        if let id {
            return .response(
                CodexRPCResponse(
                    id: id,
                    result: jsonData(object["result"]),
                    error: jsonData(object["error"])
                )
            )
        }
        guard let method else { return nil }
        return .notification(CodexRPCNotification(method: method, params: params))
    }

    private static func jsonData(_ value: Any?) -> Data? {
        guard let value, JSONSerialization.isValidJSONObject(value) else { return nil }
        return try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys])
    }
}

public struct CodexJSONLFrameDecoder: Sendable {
    private var buffer = Data()
    private let maxFrameSize: Int

    public init(maxFrameSize: Int = 1_048_576) {
        self.maxFrameSize = max(1, maxFrameSize)
    }

    public mutating func append(_ data: Data) -> [CodexRPCMessage] {
        buffer.append(data)
        guard buffer.count <= maxFrameSize else {
            buffer.removeAll(keepingCapacity: true)
            return []
        }

        var messages: [CodexRPCMessage] = []
        while let newline = buffer.firstIndex(of: 0x0A) {
            let line = buffer[..<newline]
            buffer.removeSubrange(...newline)
            guard !line.isEmpty, let message = CodexRPCMessageDecoder.decode(Data(line)) else {
                continue
            }
            messages.append(message)
        }
        return messages
    }
}
