import Foundation

public struct GeminiACPRequest: Sendable, Equatable {
    public let method: String
    public let id: Int?
    public let params: Data?

    public init(method: String, id: Int? = nil, params: Data? = nil) {
        self.method = method
        self.id = id
        self.params = params
    }
}

public enum GeminiACPMessage: Sendable, Equatable {
    case response(id: Int, result: Data?, error: Data?)
    case notification(method: String, params: Data?)
    case request(GeminiACPRequest)
}

public struct GeminiACPFrameDecoder: Sendable {
    private var buffer = Data()

    public init() {}

    public mutating func append(_ data: Data) -> [GeminiACPMessage] {
        buffer.append(data)
        var result: [GeminiACPMessage] = []
        while let newline = buffer.firstIndex(of: 0x0A) {
            let line = buffer[..<newline]
            buffer.removeSubrange(...newline)
            guard let object = try? JSONSerialization.jsonObject(with: Data(line)) as? [String: Any] else { continue }
            let id = (object["id"] as? NSNumber)?.intValue
            let method = object["method"] as? String
            let params = Self.data(object["params"])
            if let id, let method {
                result.append(.request(GeminiACPRequest(method: method, id: id, params: params)))
            } else if let id {
                result.append(.response(id: id, result: Self.data(object["result"]), error: Self.data(object["error"])))
            } else if let method {
                result.append(.notification(method: method, params: params))
            }
        }
        return result
    }

    private static func data(_ value: Any?) -> Data? {
        guard let value, JSONSerialization.isValidJSONObject(value) else { return nil }
        return try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys])
    }
}
