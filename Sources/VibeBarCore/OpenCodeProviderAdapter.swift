import Foundation

public struct OpenCodeProviderState: Sendable, Equatable {
    public let sessionID: String
    public let status: ToolActivityState
    public let statusSince: Date

    public init(sessionID: String, status: ToolActivityState, statusSince: Date) {
        self.sessionID = sessionID
        self.status = status
        self.statusSince = statusSince
    }
}

public enum OpenCodeProviderAdapter {
    public static func recordUnknownEvent(
        _ event: ServerSentEvent,
        diagnostics: AgentStatusDiagnostics = .shared
    ) {
        diagnostics.record(.unknownEvent)
    }

    public static func state(from event: ServerSentEvent, now: Date = Date()) -> OpenCodeProviderState? {
        guard let payload = jsonObject(from: event.data),
              let type = string(in: payload, keys: ["type", "event"]),
              let sessionID = string(in: payload, keys: ["sessionID", "session_id", "sessionId"]) ??
                string(in: payload["properties"] as? [String: Any], keys: ["sessionID", "session_id", "sessionId"]) else {
            return nil
        }

        let properties = payload["properties"] as? [String: Any]
        let statusObject = (payload["status"] as? [String: Any])
            ?? (properties?["status"] as? [String: Any])
        let rawStatus = string(in: payload, keys: ["status", "state"])
            ?? string(in: statusObject, keys: ["type", "status", "state"])
            ?? string(in: properties, keys: ["state"])
            ?? (type.lowercased().contains("session.idle") ? "idle" : nil)
        guard let rawStatus else { return nil }

        let status: ToolActivityState
        switch rawStatus.lowercased() {
        case "idle":
            status = .idle
        case "busy", "running", "active":
            status = .running
        case "awaiting_input", "awaitinginput", "waiting":
            status = .awaitingInput
        default:
            return nil
        }

        guard type.lowercased().contains("status") || type.lowercased().contains("idle") else {
            return nil
        }
        return OpenCodeProviderState(sessionID: sessionID, status: status, statusSince: now)
    }

    public static func resolvedInteractionIDs(
        pendingIDs: Set<String>,
        providerPendingIDs: Set<String>
    ) -> Set<String> {
        pendingIDs.subtracting(providerPendingIDs)
    }

    private static func jsonObject(from data: String) -> [String: Any]? {
        guard let bytes = data.data(using: .utf8) else { return nil }
        return try? JSONSerialization.jsonObject(with: bytes) as? [String: Any]
    }

    private static func string(in object: [String: Any]?, keys: [String]) -> String? {
        guard let object else { return nil }
        for key in keys {
            if let value = object[key] as? String, !value.isEmpty {
                return value
            }
        }
        return nil
    }
}
