import Foundation

public enum AgentCapability: String, Codable, Sendable, Hashable {
    case realtimeStatus = "realtime_status"
    case permissionReply = "permission_reply"
    case questionReply = "question_reply"
    case planReviewReply = "plan_review_reply"
    case cancel
    case resume
}

public enum AgentCapabilityResolver {
    public static func capabilities(for source: SessionSource, tool: ToolKind) -> Set<AgentCapability> {
        switch source {
        case .plugin:
            return [.realtimeStatus]
        case .sessionFile:
            if tool == .opencode {
                return [.realtimeStatus]
            }
            return []
        case .httpAPI:
            return [.realtimeStatus, .permissionReply, .questionReply, .cancel, .resume]
        case .wrapper:
            return [.realtimeStatus]
        case .processScan, .transcriptFile:
            return []
        }
    }

    public static func canReply(to interaction: PendingInteraction) -> Bool {
        if let source = interaction.transportContext["source"] {
            switch source {
            case AgentEventSource.opencodePlugin.rawValue,
                 AgentEventSource.claudePlugin.rawValue,
                 AgentEventSource.codexHook.rawValue,
                 "codex-app-server",
                 "gemini-acp",
                 "pi-rpc",
                 "oh-my-pi-rpc":
                return true
            default:
                return false
            }
        }

        // Legacy requests predate transport metadata. Preserve their existing
        // bridge behavior only for tools with a known reply path.
        switch interaction.tool {
        case .claudeCode, .codex, .opencode:
            return true
        case .aider, .gemini, .githubCopilot, .pi, .ohMyPi:
            return false
        }
    }
}
