import Foundation

public enum ToolKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case claudeCode = "claude-code"
    case codex = "codex"
    case opencode = "opencode"
    case aider = "aider"
    case gemini = "gemini"
    case githubCopilot = "github-copilot"
    case pi = "pi"
    case ohMyPi = "oh-my-pi"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .claudeCode:
            return "Claude Code"
        case .codex:
            return "Codex"
        case .opencode:
            return "OpenCode"
        case .aider:
            return "Aider"
        case .gemini:
            return "Gemini CLI"
        case .githubCopilot:
            return "GitHub Copilot"
        case .pi:
            return "Pi"
        case .ohMyPi:
            return "Oh My Pi"
        }
    }

    /// Short display name for compact UI contexts (e.g. notch collapsed state).
    public var shortDisplayName: String {
        switch self {
        case .claudeCode:
            return "Claude"
        case .codex:
            return "Codex"
        case .opencode:
            return "OpenCode"
        case .aider:
            return "Aider"
        case .gemini:
            return "Gemini"
        case .githubCopilot:
            return "Copilot"
        case .pi:
            return "Pi"
        case .ohMyPi:
            return "OMP"
        }
    }

    public var executable: String {
        switch self {
        case .claudeCode:
            return "claude"
        case .codex:
            return "codex"
        case .opencode:
            return "opencode"
        case .aider:
            return "aider"
        case .gemini:
            return "gemini"
        case .githubCopilot:
            return "copilot"
        case .pi:
            return "pi"
        case .ohMyPi:
            return "omp"
        }
    }

    /// Icon resource name for the tool
    public var iconResourceName: String {
        switch self {
        case .claudeCode:
            return "claudeCode"
        case .codex:
            return "codex"
        case .opencode:
            return "opencode"
        case .aider:
            return "aider_final"
        case .gemini:
            return "gemini"
        case .githubCopilot:
            return "github"
        case .pi:
            return "pi"
        case .ohMyPi:
            return "ohMyPi"
        }
    }

    /// SF Symbol fallback icon name for the tool
    public var iconName: String {
        switch self {
        case .claudeCode:
            return "sparkles"
        case .codex:
            return "chevron.left.forwardslash.chevron.right"
        case .opencode:
            return "network"
        case .aider:
            return "person.2.fill"
        case .gemini:
            return "diamond.fill"
        case .githubCopilot:
            return "airplane.fill"
        case .pi:
            return "function"
        case .ohMyPi:
            return "bolt.fill"
        }
    }

    public static func fromCLIArgument(_ value: String) -> ToolKind? {
        switch value.lowercased() {
        case "claude", "claude-code", "claudecode":
            return .claudeCode
        case "codex":
            return .codex
        case "opencode", "open-code", "open_code":
            return .opencode
        case "aider":
            return .aider
        case "gemini", "gemini-cli", "geminicli":
            return .gemini
        case "copilot", "github-copilot", "githubcopilot", "github_copilot":
            return .githubCopilot
        case "pi":
            return .pi
        case "omp", "oh-my-pi", "oh_my_pi":
            return .ohMyPi
        default:
            return nil
        }
    }

    public static func detect(command: String, args: String) -> ToolKind? {
        let commandName = DetectorSupport.pathBasename(command).lowercased()

        // Direct match on binary name
        if commandName == "claude" { return .claudeCode }
        if commandName == "codex" { return .codex }
        if commandName == "opencode" { return .opencode }
        if commandName == "aider" { return .aider }
        if commandName == "gemini" { return .gemini }
        if commandName == "copilot" { return .githubCopilot }
        if commandName == "pi" { return .pi }
        if commandName == "omp" { return .ohMyPi }

        // For runtime-based invocations (e.g. `/usr/bin/env claude`, `node .../claude`),
        // check the basename of the first two arg tokens only.
        let tokens = args.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
        for token in tokens.prefix(2) {
            let name = DetectorSupport.pathBasename(String(token)).lowercased()
            if name == "claude" { return .claudeCode }
            if name == "codex" { return .codex }
            if name == "opencode" { return .opencode }
            if name == "aider" { return .aider }
            if name == "gemini" { return .gemini }
            if name == "copilot" { return .githubCopilot }
            if name == "pi" { return .pi }
            if name == "omp" { return .ohMyPi }
        }

        return nil
    }
}

public enum SessionSource: String, Codable, Sendable {
    case wrapper
    case processScan = "process_scan"
    case plugin
    case httpAPI = "http_api"
    case transcriptFile = "transcript_file"
    case sessionFile = "session_file"
}

public enum StatusConfidence: String, Codable, Sendable {
    case reliable
    case inferred
    case unknown
}

public enum StatusEvidence: String, Codable, Sendable {
    case providerProtocol = "provider_protocol"
    case runtimeEvent = "runtime_event"
    case persistedRuntimeEvent = "persisted_runtime_event"
    case transcriptActivity = "transcript_activity"
    case processLiveness = "process_liveness"
    case unknown
}

public enum TerminalClientKind: String, Codable, CaseIterable, Sendable {
    case kitty
    case ghostty
    case wezterm
    case iterm
    case warp
    case terminal
    case unknown
}

public enum SessionManagerKind: String, Codable, CaseIterable, Sendable {
    case none
    case tmux
    case zellij
    case unknown
}

public enum SessionOriginKind: String, Codable, CaseIterable, Sendable {
    case cli
    case desktop
    case unknown
}

public enum SessionTitleSource: String, Codable, CaseIterable, Sendable {
    case explicit
    case derived
}

public enum InteractionKind: String, Codable, CaseIterable, Sendable {
    case permission
    case question
    case planReview = "plan_review"
}

public struct InteractionOption: Codable, Identifiable, Sendable, Equatable {
    public var id: String
    public var label: String
    public var detail: String?

    public init(
        id: String,
        label: String,
        detail: String? = nil
    ) {
        self.id = id
        self.label = label
        self.detail = detail
    }
}

public struct InteractionPrompt: Codable, Sendable, Equatable {
    public var id: String
    public var title: String
    public var options: [InteractionOption]
    public var allowsFreeText: Bool
    public var allowsMultipleSelection: Bool
    public var metadata: [String: String]

    public init(
        id: String,
        title: String,
        options: [InteractionOption] = [],
        allowsFreeText: Bool = false,
        allowsMultipleSelection: Bool = false,
        metadata: [String: String] = [:]
    ) {
        self.id = id
        self.title = title
        self.options = options
        self.allowsFreeText = allowsFreeText
        self.allowsMultipleSelection = allowsMultipleSelection
        self.metadata = metadata
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case options
        case allowsFreeText = "allows_free_text"
        case allowsMultipleSelection = "allows_multiple_selection"
        case metadata
    }
}

public enum InteractionDecisionBehavior: String, Codable, CaseIterable, Sendable {
    case allow
    case deny
    case select
    case text
}

public struct InteractionDecision: Codable, Sendable, Equatable {
    public var behavior: InteractionDecisionBehavior
    public var optionID: String?
    public var text: String?
    public var metadata: [String: String]

    public init(
        behavior: InteractionDecisionBehavior,
        optionID: String? = nil,
        text: String? = nil,
        metadata: [String: String] = [:]
    ) {
        self.behavior = behavior
        self.optionID = optionID
        self.text = text
        self.metadata = metadata
    }
}

public struct PendingInteraction: Codable, Identifiable, Sendable, Equatable {
    public var id: String
    public var sessionID: String
    public var tool: ToolKind
    public var kind: InteractionKind
    public var title: String?
    public var message: String
    public var options: [InteractionOption]
    public var prompts: [InteractionPrompt]
    public var allowsFreeText: Bool
    public var requestedAt: Date
    public var expiresAt: Date?
    public var transportContext: [String: String]

    public init(
        id: String,
        sessionID: String,
        tool: ToolKind,
        kind: InteractionKind,
        title: String? = nil,
        message: String,
        options: [InteractionOption] = [],
        prompts: [InteractionPrompt] = [],
        allowsFreeText: Bool = false,
        requestedAt: Date,
        expiresAt: Date? = nil,
        transportContext: [String: String] = [:]
    ) {
        self.id = id
        self.sessionID = sessionID
        self.tool = tool
        self.kind = kind
        self.title = title
        self.message = message
        self.options = options
        self.prompts = prompts
        self.allowsFreeText = allowsFreeText
        self.requestedAt = requestedAt
        self.expiresAt = expiresAt
        self.transportContext = transportContext
    }

    enum CodingKeys: String, CodingKey {
        case id
        case sessionID = "session_id"
        case tool
        case kind
        case title
        case message
        case options
        case prompts
        case allowsFreeText = "allows_free_text"
        case requestedAt = "requested_at"
        case expiresAt = "expires_at"
        case transportContext = "transport_context"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        sessionID = try container.decode(String.self, forKey: .sessionID)
        tool = try container.decode(ToolKind.self, forKey: .tool)
        kind = try container.decode(InteractionKind.self, forKey: .kind)
        title = try container.decodeIfPresent(String.self, forKey: .title)
        message = try container.decode(String.self, forKey: .message)
        options = try container.decodeIfPresent([InteractionOption].self, forKey: .options) ?? []
        prompts = try container.decodeIfPresent([InteractionPrompt].self, forKey: .prompts) ?? []
        allowsFreeText = try container.decodeIfPresent(Bool.self, forKey: .allowsFreeText) ?? false
        requestedAt = try container.decode(Date.self, forKey: .requestedAt)
        expiresAt = try container.decodeIfPresent(Date.self, forKey: .expiresAt)
        transportContext = try container.decodeIfPresent([String: String].self, forKey: .transportContext) ?? [:]
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(sessionID, forKey: .sessionID)
        try container.encode(tool, forKey: .tool)
        try container.encode(kind, forKey: .kind)
        try container.encodeIfPresent(title, forKey: .title)
        try container.encode(message, forKey: .message)
        try container.encode(options, forKey: .options)
        try container.encode(prompts, forKey: .prompts)
        try container.encode(allowsFreeText, forKey: .allowsFreeText)
        try container.encode(requestedAt, forKey: .requestedAt)
        try container.encodeIfPresent(expiresAt, forKey: .expiresAt)
        if !transportContext.isEmpty {
            try container.encode(transportContext, forKey: .transportContext)
        }
    }

    public var isLegacyOpenCodePermission: Bool {
        guard tool == .opencode, kind == .permission, options.isEmpty else {
            return false
        }

        let requestKind = transportContext["request_kind"]?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        return requestKind == "permission" || transportContext["opencode_request_id"] != nil
    }

    public var displayOptions: [InteractionOption] {
        if isLegacyOpenCodePermission {
            return [
                InteractionOption(id: "once", label: "Allow once"),
                InteractionOption(id: "always", label: "Allow always"),
                InteractionOption(id: "reject", label: "Reject"),
            ]
        }

        return options
    }
}

public struct TerminalContext: Codable, Sendable, Equatable {
    public var clientKind: TerminalClientKind
    public var bundleIdentifier: String?
    public var clientControlAddress: String?
    public var tty: String?
    public var clientSessionID: String?
    public var clientWindowID: String?
    public var clientTabID: String?
    public var clientNativeSessionID: String?
    public var clientTabTitle: String?
    public var clientTabIndex: Int?
    public var sessionManagerKind: SessionManagerKind
    public var sessionManagerSessionID: String?
    public var sessionManagerPaneID: String?
    public var sessionManagerTabName: String?
    public var sessionManagerTabIndex: Int?
    public var origin: SessionOriginKind

    public init(
        clientKind: TerminalClientKind = .unknown,
        bundleIdentifier: String? = nil,
        clientControlAddress: String? = nil,
        tty: String? = nil,
        clientSessionID: String? = nil,
        clientWindowID: String? = nil,
        clientTabID: String? = nil,
        clientNativeSessionID: String? = nil,
        clientTabTitle: String? = nil,
        clientTabIndex: Int? = nil,
        sessionManagerKind: SessionManagerKind = .unknown,
        sessionManagerSessionID: String? = nil,
        sessionManagerPaneID: String? = nil,
        sessionManagerTabName: String? = nil,
        sessionManagerTabIndex: Int? = nil,
        origin: SessionOriginKind = .unknown
    ) {
        self.clientKind = clientKind
        self.bundleIdentifier = bundleIdentifier
        self.clientControlAddress = clientControlAddress
        self.tty = tty
        self.clientSessionID = clientSessionID
        self.clientWindowID = clientWindowID
        self.clientTabID = clientTabID
        self.clientNativeSessionID = clientNativeSessionID
        self.clientTabTitle = clientTabTitle
        self.clientTabIndex = clientTabIndex
        self.sessionManagerKind = sessionManagerKind
        self.sessionManagerSessionID = sessionManagerSessionID
        self.sessionManagerPaneID = sessionManagerPaneID
        self.sessionManagerTabName = sessionManagerTabName
        self.sessionManagerTabIndex = sessionManagerTabIndex
        self.origin = origin
    }
}

public enum ToolActivityState: String, Codable, CaseIterable, Sendable {
    case completed
    case idle
    case running
    case awaitingInput = "awaiting_input"
    case unknown

    @MainActor public var displayName: String {
        switch self {
        case .completed:
            return L10n.shared.string(.stateCompleted)
        case .idle:
            return L10n.shared.string(.stateIdle)
        case .running:
            return L10n.shared.string(.stateRunning)
        case .awaitingInput:
            return L10n.shared.string(.stateAwaitingInput)
        case .unknown:
            return L10n.shared.string(.stateUnknown)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        switch raw {
        case "idle":
            self = .idle
        case "running":
            self = .running
        case "awaiting_input":
            self = .awaitingInput
        case "completed":
            // Backward compat: completed → idle
            self = .idle
        default:
            self = .unknown
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public enum ToolOverallState: String, Codable, CaseIterable, Sendable {
    case stopped
    case completed
    case idle
    case running
    case awaitingInput = "awaiting_input"
    case unknown

    @MainActor public var displayName: String {
        switch self {
        case .stopped:
            return L10n.shared.string(.stateStopped)
        case .completed:
            return L10n.shared.string(.stateCompleted)
        case .idle:
            return L10n.shared.string(.stateIdle)
        case .running:
            return L10n.shared.string(.stateRunning)
        case .awaitingInput:
            return L10n.shared.string(.stateAwaitingInput)
        case .unknown:
            return L10n.shared.string(.stateUnknown)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        switch raw {
        case "stopped":
            self = .stopped
        case "idle", "completed":
            self = .idle
        case "running":
            self = .running
        case "awaiting_input":
            self = .awaitingInput
        default:
            self = .unknown
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

public struct SessionSnapshot: Codable, Identifiable, Sendable {
    public var id: String
    public var tool: ToolKind
    public var pid: Int32
    public var parentPID: Int32?
    public var status: ToolActivityState
    public var source: SessionSource
    public var statusConfidence: StatusConfidence
    public var statusEvidence: StatusEvidence
    public var capabilities: Set<AgentCapability>
    public var startedAt: Date
    public var updatedAt: Date
    public var statusSince: Date?
    public var idleSince: Date?
    public var lastOutputAt: Date?
    public var lastInputAt: Date?
    public var cwd: String?
    public var command: [String]
    public var notes: String?
    public var title: String?
    public var titleSource: SessionTitleSource?
    public var currentTask: String?
    public var lastUserMessage: String?
    public var runningSummary: String?
    public var pendingInteractionID: String?
    public var terminalContext: TerminalContext?

    public init(
        id: String,
        tool: ToolKind,
        pid: Int32,
        parentPID: Int32? = nil,
        status: ToolActivityState,
        source: SessionSource,
        statusConfidence: StatusConfidence? = nil,
        statusEvidence: StatusEvidence? = nil,
        capabilities: Set<AgentCapability>? = nil,
        startedAt: Date,
        updatedAt: Date,
        statusSince: Date? = nil,
        idleSince: Date? = nil,
        lastOutputAt: Date? = nil,
        lastInputAt: Date? = nil,
        cwd: String? = nil,
        command: [String],
        notes: String? = nil,
        title: String? = nil,
        titleSource: SessionTitleSource? = nil,
        currentTask: String? = nil,
        lastUserMessage: String? = nil,
        runningSummary: String? = nil,
        pendingInteractionID: String? = nil,
        terminalContext: TerminalContext? = nil
    ) {
        self.id = id
        self.tool = tool
        self.pid = pid
        self.parentPID = parentPID
        self.status = status
        self.source = source
        self.statusConfidence = statusConfidence ?? Self.defaultStatusConfidence(source: source, id: id)
        self.statusEvidence = statusEvidence ?? Self.defaultStatusEvidence(source: source, id: id)
        self.capabilities = capabilities ?? AgentCapabilityResolver.capabilities(for: source, tool: tool)
        self.startedAt = startedAt
        self.updatedAt = updatedAt
        self.statusSince = statusSince
        self.idleSince = idleSince
        self.lastOutputAt = lastOutputAt
        self.lastInputAt = lastInputAt
        self.cwd = cwd
        self.command = command
        self.notes = notes
        self.title = title
        self.titleSource = titleSource
        self.currentTask = currentTask
        self.lastUserMessage = lastUserMessage
        self.runningSummary = runningSummary
        self.pendingInteractionID = pendingInteractionID
        self.terminalContext = terminalContext
    }

    private enum CodingKeys: String, CodingKey {
        case id, tool, pid
        case parentPID
        case status, source
        case statusConfidence
        case statusEvidence
        case capabilities
        case startedAt
        case updatedAt
        case statusSince
        case idleSince
        case lastOutputAt
        case lastInputAt
        case cwd, command, notes, title
        case titleSource
        case currentTask
        case lastUserMessage
        case runningSummary
        case pendingInteractionID
        case terminalContext
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let id = try container.decode(String.self, forKey: .id)
        let source = try container.decode(SessionSource.self, forKey: .source)
        self.init(
            id: id,
            tool: try container.decode(ToolKind.self, forKey: .tool),
            pid: try container.decode(Int32.self, forKey: .pid),
            parentPID: try container.decodeIfPresent(Int32.self, forKey: .parentPID),
            status: try container.decode(ToolActivityState.self, forKey: .status),
            source: source,
            statusConfidence: try container.decodeIfPresent(StatusConfidence.self, forKey: .statusConfidence),
            statusEvidence: try container.decodeIfPresent(StatusEvidence.self, forKey: .statusEvidence),
            capabilities: try container.decodeIfPresent(Set<AgentCapability>.self, forKey: .capabilities),
            startedAt: try container.decode(Date.self, forKey: .startedAt),
            updatedAt: try container.decode(Date.self, forKey: .updatedAt),
            statusSince: try container.decodeIfPresent(Date.self, forKey: .statusSince),
            idleSince: try container.decodeIfPresent(Date.self, forKey: .idleSince),
            lastOutputAt: try container.decodeIfPresent(Date.self, forKey: .lastOutputAt),
            lastInputAt: try container.decodeIfPresent(Date.self, forKey: .lastInputAt),
            cwd: try container.decodeIfPresent(String.self, forKey: .cwd),
            command: try container.decode([String].self, forKey: .command),
            notes: try container.decodeIfPresent(String.self, forKey: .notes),
            title: try container.decodeIfPresent(String.self, forKey: .title),
            titleSource: try container.decodeIfPresent(SessionTitleSource.self, forKey: .titleSource),
            currentTask: try container.decodeIfPresent(String.self, forKey: .currentTask),
            lastUserMessage: try container.decodeIfPresent(String.self, forKey: .lastUserMessage),
            runningSummary: try container.decodeIfPresent(String.self, forKey: .runningSummary),
            pendingInteractionID: try container.decodeIfPresent(String.self, forKey: .pendingInteractionID),
            terminalContext: try container.decodeIfPresent(TerminalContext.self, forKey: .terminalContext)
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(tool, forKey: .tool)
        try container.encode(pid, forKey: .pid)
        try container.encodeIfPresent(parentPID, forKey: .parentPID)
        try container.encode(status, forKey: .status)
        try container.encode(source, forKey: .source)
        try container.encode(statusConfidence, forKey: .statusConfidence)
        try container.encode(statusEvidence, forKey: .statusEvidence)
        try container.encode(capabilities, forKey: .capabilities)
        try container.encode(startedAt, forKey: .startedAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encodeIfPresent(statusSince, forKey: .statusSince)
        try container.encodeIfPresent(idleSince, forKey: .idleSince)
        try container.encodeIfPresent(lastOutputAt, forKey: .lastOutputAt)
        try container.encodeIfPresent(lastInputAt, forKey: .lastInputAt)
        try container.encodeIfPresent(cwd, forKey: .cwd)
        try container.encode(command, forKey: .command)
        try container.encodeIfPresent(notes, forKey: .notes)
        try container.encodeIfPresent(title, forKey: .title)
        try container.encodeIfPresent(titleSource, forKey: .titleSource)
        try container.encodeIfPresent(currentTask, forKey: .currentTask)
        try container.encodeIfPresent(lastUserMessage, forKey: .lastUserMessage)
        try container.encodeIfPresent(runningSummary, forKey: .runningSummary)
        try container.encodeIfPresent(pendingInteractionID, forKey: .pendingInteractionID)
        try container.encodeIfPresent(terminalContext, forKey: .terminalContext)
    }

    private static func defaultStatusConfidence(source: SessionSource, id: String) -> StatusConfidence {
        switch source {
        case .plugin:
            return .reliable
        case .httpAPI:
            return .reliable
        case .processScan:
            return .unknown
        case .transcriptFile, .sessionFile, .wrapper:
            return id.hasPrefix("opencode-http-") ? .reliable : .inferred
        }
    }

    private static func defaultStatusEvidence(source: SessionSource, id: String) -> StatusEvidence {
        switch source {
        case .plugin:
            return .runtimeEvent
        case .httpAPI:
            return .providerProtocol
        case .processScan:
            return .processLiveness
        case .transcriptFile:
            return .transcriptActivity
        case .sessionFile:
            return id.hasPrefix("opencode-http-") ? .providerProtocol : .persistedRuntimeEvent
        case .wrapper:
            return .runtimeEvent
        }
    }

    public var currentStatusSince: Date {
        if let statusSince {
            return statusSince
        }
        switch status {
        case .completed:
            return idleSince ?? startedAt
        case .idle:
            return idleSince ?? startedAt
        case .awaitingInput:
            return lastInputAt ?? startedAt
        case .running, .unknown:
            return startedAt
        }
    }
}

public struct SessionFileEnvelope: Codable, Sendable {
    public var version: Int
    public var session: SessionSnapshot

    public init(version: Int = 1, session: SessionSnapshot) {
        self.version = version
        self.session = session
    }
}

public struct InteractionFileEnvelope: Codable, Sendable {
    public var version: Int
    public var interaction: PendingInteraction

    public init(version: Int = 1, interaction: PendingInteraction) {
        self.version = version
        self.interaction = interaction
    }
}

public struct ToolSummary: Sendable {
    public var tool: ToolKind
    public var total: Int
    public var counts: [ToolActivityState: Int]
    public var overall: ToolOverallState

    public init(tool: ToolKind, total: Int, counts: [ToolActivityState: Int], overall: ToolOverallState) {
        self.tool = tool
        self.total = total
        self.counts = counts
        self.overall = overall
    }
}

public struct GlobalSummary: Sendable {
    public var total: Int
    public var counts: [ToolActivityState: Int]
    public var byTool: [ToolKind: ToolSummary]
    public var updatedAt: Date

    public init(total: Int, counts: [ToolActivityState: Int], byTool: [ToolKind: ToolSummary], updatedAt: Date) {
        self.total = total
        self.counts = counts
        self.byTool = byTool
        self.updatedAt = updatedAt
    }
}
