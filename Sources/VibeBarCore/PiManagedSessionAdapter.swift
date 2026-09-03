import Foundation

public enum PiManagedSessionAdapter {
    public static func capabilities(for product: PiRPCProduct) -> Set<AgentCapability> {
        [.realtimeStatus, .permissionReply, .questionReply, .cancel, .resume]
    }

    public static func interaction(from data: Data, product: PiRPCProduct) -> PendingInteraction? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              object["type"] as? String == "extension_ui_request",
              let id = object["id"] as? String,
              let method = object["method"] as? String else { return nil }
        let options = (object["options"] as? [String] ?? []).map { InteractionOption(id: $0, label: $0) }
        let tool = product == .pi ? ToolKind.pi : .ohMyPi
        return PendingInteraction(
            id: "pi-rpc-\(id)",
            sessionID: "\(product.rawValue)-rpc",
            tool: tool,
            kind: method == "confirm" ? .permission : .question,
            title: object["title"] as? String,
            message: object["message"] as? String ?? "需要用户操作",
            options: options,
            allowsFreeText: method == "input" || method == "editor",
            requestedAt: Date(),
            transportContext: [
                "source": "\(product.rawValue)-rpc",
                "rpc_request_id": id,
                "ui_method": method,
            ]
        )
    }
}
