import Foundation

public enum GeminiManagedSessionAdapter {
    public static func interaction(from request: GeminiACPRequest, now: Date = Date()) -> PendingInteraction? {
        guard request.method == "session/requestPermission",
              let id = request.id,
              let params = request.params.flatMap({ try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }),
              let sessionID = (params["sessionId"] as? String) ?? (params["session_id"] as? String) else { return nil }

        let options = (params["options"] as? [[String: Any]] ?? []).compactMap { option -> InteractionOption? in
            guard let optionID = option["optionId"] as? String ?? option["id"] as? String else { return nil }
            return InteractionOption(id: optionID, label: option["name"] as? String ?? optionID, detail: option["description"] as? String)
        }
        return PendingInteraction(
            id: "gemini-acp-request-\(id)",
            sessionID: "gemini-acp-\(sessionID)",
            tool: .gemini,
            kind: .permission,
            title: params["title"] as? String ?? "需要权限确认",
            message: params["message"] as? String ?? "请选择权限操作",
            options: options,
            requestedAt: now,
            transportContext: ["source": "gemini-acp", "rpc_request_id": String(id), "session_id": sessionID]
        )
    }
}
