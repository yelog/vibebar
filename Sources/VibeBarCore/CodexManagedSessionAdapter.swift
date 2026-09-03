import Foundation

public enum CodexManagedSessionAdapter {
    public static func sessionState(
        from notification: CodexRPCNotification,
        now: Date = Date()
    ) -> SessionSnapshot? {
        guard notification.method == "thread/status/changed",
              let params = object(from: notification.params),
              let threadID = string(in: params, keys: ["threadId", "thread_id"]),
              let status = status(from: params, now: now) else {
            return nil
        }

        return SessionSnapshot(
            id: "codex-app-server-\(threadID)",
            tool: .codex,
            pid: 0,
            status: status,
            source: .httpAPI,
            statusConfidence: .reliable,
            statusEvidence: .providerProtocol,
            capabilities: [.realtimeStatus, .permissionReply, .cancel, .resume],
            startedAt: now,
            updatedAt: now,
            statusSince: now,
            command: ["codex", "app-server"]
        )
    }

    public static func interaction(
        from request: CodexRPCRequest,
        now: Date = Date()
    ) -> PendingInteraction? {
        guard let requestID = request.id,
              let params = object(from: request.params),
              let threadID = string(in: params, keys: ["threadId", "thread_id"]),
              let kind = interactionKind(for: request.method) else {
            return nil
        }

        let options = (params["availableDecisions"] as? [String] ?? params["available_decisions"] as? [String] ?? [])
            .map { InteractionOption(id: $0, label: $0) }
        let questionOptions: [InteractionOption] = (params["questions"] as? [[String: Any]] ?? []).flatMap { question in
            (question["options"] as? [[String: Any]] ?? []).compactMap { option -> InteractionOption? in
                guard let label = option["label"] as? String else { return nil }
                return InteractionOption(id: label, label: label, detail: option["description"] as? String)
            }
        }

        let effectiveOptions = options.isEmpty ? questionOptions : options
        return PendingInteraction(
            id: "codex-request-\(requestID)",
            sessionID: "codex-app-server-\(threadID)",
            tool: .codex,
            kind: kind,
            title: string(in: params, keys: ["title", "reason"]),
            message: string(in: params, keys: ["command", "question", "reason"]) ?? request.method,
            options: effectiveOptions,
            allowsFreeText: kind == .question,
            requestedAt: now,
            transportContext: [
                "source": "codex-app-server",
                "rpc_request_id": String(requestID),
                "thread_id": threadID,
                "method": request.method,
            ]
        )
    }

    public static func responseData(
        for requestID: Int,
        decision: InteractionDecision?
    ) -> Data {
        var result: [String: Any] = [:]
        if let decision {
            result["decision"] = decision.optionID ?? decision.behavior.rawValue
            if let text = decision.text { result["text"] = text }
        }
        return (try? JSONSerialization.data(withJSONObject: ["id": requestID, "result": result], options: [.sortedKeys])) ?? Data()
    }

    private static func interactionKind(for method: String) -> InteractionKind? {
        switch method {
        case "item/commandExecution/requestApproval", "item/fileChange/requestApproval", "item/permissions/requestApproval":
            return .permission
        case "tool/requestUserInput", "item/tool/requestUserInput":
            return .question
        default:
            return nil
        }
    }

    private static func status(from params: [String: Any], now: Date) -> ToolActivityState? {
        let rawStatusValue = params["status"]
        let rawType: String?
        if let status = rawStatusValue as? [String: Any] {
            rawType = status["type"] as? String
            if rawType == "active",
               let flags = status["activeFlags"] as? [String],
               flags.contains("waitingOnApproval") {
                return .awaitingInput
            }
        } else {
            rawType = rawStatusValue as? String
        }

        switch rawType?.lowercased() {
        case "active": return .running
        case "idle": return .idle
        case "systemerror", "system_error": return .unknown
        case "notloaded", "not_loaded": return .unknown
        default: return nil
        }
    }

    private static func object(from data: Data?) -> [String: Any]? {
        guard let data else { return nil }
        return try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }

    private static func string(in object: [String: Any], keys: [String]) -> String? {
        for key in keys where object[key] is String {
            if let value = object[key] as? String, !value.isEmpty { return value }
        }
        return nil
    }
}
