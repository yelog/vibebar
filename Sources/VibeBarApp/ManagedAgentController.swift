import Foundation
import VibeBarCore

/// Owns provider processes explicitly started by VibeBar. Attached terminal
/// sessions continue to use hooks and detectors and never share this state.
@MainActor
final class ManagedAgentController {
    static let shared = ManagedAgentController()

    private let store = SessionFileStore()
    private let interactionStore = InteractionStore()
    private var codexClient: CodexAppServerClient?
    private var codexSessions: [String: SessionSnapshot] = [:]
    private var codexInteractions: [String: PendingInteraction] = [:]

    private init() {}

    func startConfiguredSessions(onChange: @escaping @MainActor () -> Void) {
        let manager = CLISettingsManager.shared
        guard manager.isEnabled(.codex), manager.isManagedModeEnabled(.codex) else {
            stopCodex()
            return
        }
        guard codexClient == nil else { return }

        let client = CodexAppServerClient()
        do {
            try client.start { [weak self] message in
                Task { @MainActor in
                    self?.handle(message, onChange: onChange)
                }
            }
            codexClient = client
            let params = try JSONSerialization.data(withJSONObject: [
                "clientInfo": [
                    "name": "vibebar",
                    "title": "VibeBar",
                    "version": "1.0",
                ],
            ], options: [.sortedKeys])
            Task { [weak self] in
                guard let self else { return }
                do {
                    _ = try await client.request(method: "initialize", params: params)
                    try client.sendNotification(method: "initialized", params: Data("{}".utf8))
                } catch {
                    await MainActor.run { self.stopCodex() }
                }
            }
        } catch {
            codexClient = nil
        }
    }

    func stopCodex() {
        codexClient?.stop()
        codexClient = nil
        for session in codexSessions.values {
            store.delete(sessionID: session.id)
            interactionStore.deleteAll(sessionID: session.id)
        }
        codexSessions.removeAll()
        codexInteractions.removeAll()
    }

    func startSession(cwd: String? = nil, onChange: @escaping @MainActor () -> Void) async -> Bool {
        guard let client = codexClient else { return false }
        do {
            let data = try await client.startThread(cwd: cwd)
            guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                return false
            }
            let thread = object["thread"] as? [String: Any] ?? object
            guard
                  let threadID = thread["id"] as? String else {
                return false
            }
            let now = Date()
            let session = SessionSnapshot(
                id: "codex-app-server-\(threadID)",
                tool: .codex,
                pid: client.processIdentifier ?? 0,
                status: .idle,
                source: .httpAPI,
                statusConfidence: .reliable,
                statusEvidence: .providerProtocol,
                capabilities: [.realtimeStatus, .permissionReply, .questionReply, .cancel, .resume],
                startedAt: now,
                updatedAt: now,
                statusSince: now,
                cwd: cwd,
                command: ["codex", "app-server"]
            )
            codexSessions[session.id] = session
            try? store.write(session)
            onChange()
            return true
        } catch {
            return false
        }
    }

    func resolve(_ interaction: PendingInteraction, decision: InteractionDecision) async -> Bool {
        guard interaction.transportContext["source"] == "codex-app-server",
              let requestID = Int(interaction.transportContext["rpc_request_id"] ?? ""),
              let client = codexClient else {
            return false
        }

        var result: [String: Any] = [
            "decision": decision.optionID ?? decision.behavior.rawValue,
        ]
        if interaction.kind == .question {
            let answers = decision.metadata
                .filter { $0.key.hasPrefix("answer.") }
                .sorted { $0.key < $1.key }
                .map(\.value)
            result["answers"] = answers.map { [$0] }
        }
        guard let data = try? JSONSerialization.data(withJSONObject: result, options: [.sortedKeys]) else {
            return false
        }

        do {
            try client.respond(to: requestID, result: data)
            codexInteractions.removeValue(forKey: interaction.id)
            interactionStore.delete(id: interaction.id)
            if var session = codexSessions[interaction.sessionID] {
                session.pendingInteractionID = nil
                session.status = .running
                session.statusSince = Date()
                session.updatedAt = Date()
                try? store.write(session)
                codexSessions[session.id] = session
            }
            return true
        } catch {
            return false
        }
    }

    private func handle(
        _ message: CodexRPCMessage,
        onChange: @escaping @MainActor () -> Void
    ) {
        switch message {
        case .notification(let notification):
            guard let session = CodexManagedSessionAdapter.sessionState(from: notification) else { return }
            var updated = codexSessions[session.id] ?? session
            updated.pid = codexClient?.processIdentifier ?? updated.pid
            updated.status = session.status
            updated.statusSince = session.statusSince
            updated.updatedAt = session.updatedAt
            updated.statusConfidence = .reliable
            updated.statusEvidence = .providerProtocol
            if session.status != .awaitingInput {
                updated.pendingInteractionID = nil
            }
            try? store.write(updated)
            codexSessions[updated.id] = updated
            onChange()
        case .serverRequest(let request):
            guard let interaction = CodexManagedSessionAdapter.interaction(from: request) else { return }
            codexInteractions[interaction.id] = interaction
            try? interactionStore.write(interaction)
            if var session = codexSessions[interaction.sessionID] {
                session.status = .awaitingInput
                session.pendingInteractionID = interaction.id
                session.updatedAt = interaction.requestedAt
                session.statusSince = interaction.requestedAt
                try? store.write(session)
                codexSessions[session.id] = session
            } else {
                let now = interaction.requestedAt
                let session = SessionSnapshot(
                    id: interaction.sessionID,
                    tool: .codex,
                    pid: codexClient?.processIdentifier ?? 0,
                    status: .awaitingInput,
                    source: .httpAPI,
                    statusConfidence: .reliable,
                    statusEvidence: .providerProtocol,
                    capabilities: [.realtimeStatus, .permissionReply, .questionReply, .cancel, .resume],
                    startedAt: now,
                    updatedAt: now,
                    statusSince: now,
                    cwd: nil,
                    command: ["codex", "app-server"],
                    pendingInteractionID: interaction.id
                )
                codexSessions[session.id] = session
                try? store.write(session)
            }
            onChange()
        case .response:
            break
        }
    }
}
