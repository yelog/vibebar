import Foundation

public enum PiRPCProduct: String, Codable, Sendable {
    case pi
    case ohMyPi = "oh-my-pi"
}

public struct PiRPCState: Sendable, Equatable {
    public let sessionID: String
    public let isStreaming: Bool
    public let isCompacting: Bool
    public let queuedMessageCount: Int

    public init(sessionID: String, isStreaming: Bool, isCompacting: Bool, queuedMessageCount: Int) {
        self.sessionID = sessionID
        self.isStreaming = isStreaming
        self.isCompacting = isCompacting
        self.queuedMessageCount = queuedMessageCount
    }

    public var status: ToolActivityState {
        isStreaming || isCompacting ? .running : .idle
    }
}

public enum PiRPCProtocol {
    public static func state(from data: Data) -> PiRPCState? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        let state = object["data"] as? [String: Any] ?? object
        guard
              let sessionID = state["sessionId"] as? String else { return nil }
        return PiRPCState(
            sessionID: sessionID,
            isStreaming: state["isStreaming"] as? Bool ?? false,
            isCompacting: state["isCompacting"] as? Bool ?? false,
            queuedMessageCount: state["queuedMessageCount"] as? Int
                ?? state["pendingMessageCount"] as? Int
                ?? 0
        )
    }

    public static func isSettledEvent(_ type: String, product: PiRPCProduct) -> Bool {
        switch product {
        case .pi:
            return type == "agent_settled"
        case .ohMyPi:
            return type == "agent_settled" || type == "session_stop"
        }
    }
}
