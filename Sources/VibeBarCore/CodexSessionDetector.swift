import Foundation
import SQLite3

public struct CodexSessionDetector: AgentDetector {
    private static let sqliteTransient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
    /// Bump when a parser output shape changes so prior cached summaries are invalidated.
    private static let parserVersion = 1
    private static let sessionIndexCache = TranscriptSummaryCache<[String: SessionIndexEntry]?>()
    private static let rolloutSummaryCache = TranscriptSummaryCache<CodexCachedRollout?>()
    private static let directoryIndexCache = CodexDirectoryIndexCache()

    /// Cached value for one rollout file: the fold state plus the incremental
    /// read position so appended lines can be applied without re-parsing.
    private struct CodexCachedRollout: Sendable {
        var foldState: RolloutFoldState?
        var readerState: IncrementalJSONLReaderState?
    }

    /// Mutable state threaded through rollout line folding. The in-flight tool
    /// call map must persist across incremental reads to compute the latest
    /// in-flight tool call timestamp.
    private struct RolloutFoldState: Sendable {
        var summary: RolloutSummary?
        var inFlightToolCalls: [String: Date] = [:]
    }

    private struct SessionIndexEntry: Decodable, Sendable {
        let id: String
        let threadName: String?
        let updatedAt: Date

        enum CodingKeys: String, CodingKey {
            case id
            case threadName = "thread_name"
            case updatedAt = "updated_at"
        }
    }

    private struct RolloutSummary: Sendable {
        var id: String
        var startedAt: Date?
        var updatedAt: Date?
        var lastActivityAt: Date?
        var lastInFlightToolCallAt: Date?
        var lastTerminalTurnCompletedAt: Date?
        var awaitingInputAt: Date?
        var cwd: String?
        var source: SessionOriginKind
        var originator: String?
        var firstUserMessage: String?
        var lastUserMessage: String?
        var runningSummary: String?
        var rolloutPath: String?
    }

    private enum UpdatePlanRunningSummaryResult: Sendable {
        case ignore
        case clear
        case value(String)
    }

    private struct ProcessCandidate: Sendable {
        let pid: Int32
        let ppid: Int32
        let elapsedSeconds: Int
        let cpu: Double
        let command: String
        let args: String
        let cwd: String?
        let threadID: String?
        let terminalContext: TerminalContext?
    }

    typealias EnvironmentProvider = @Sendable (Int32) async -> [String: String]
    typealias CWDProvider = @Sendable ([Int32]) async -> [Int32: String]

    private let baseDirectory: URL
    private let recentSessionWindow: TimeInterval
    private let runningWindow: TimeInterval
    private let awaitingWindow: TimeInterval
    private let processCorrelationWindow: TimeInterval
    private let environmentProvider: EnvironmentProvider
    private let cwdProvider: CWDProvider
    private let metadataStore: CodexSessionMetadataStore
    private let diagnostics: EnergyDiagnostics
    private let runningCPUThreshold = 0.5

    public init(
        baseDirectory: URL? = nil,
        recentSessionWindow: TimeInterval = 90,
        runningWindow: TimeInterval = 12,
        awaitingWindow: TimeInterval = 30,
        diagnostics: EnergyDiagnostics = .shared
    ) {
        self.init(
            baseDirectory: baseDirectory,
            recentSessionWindow: recentSessionWindow,
            runningWindow: runningWindow,
            awaitingWindow: awaitingWindow,
            processCorrelationWindow: 30 * 60,
            diagnostics: diagnostics,
            environmentProvider: { pid in
                await DetectorSupport.getProcessEnvironment(pid: pid)
            },
            cwdProvider: { pids in
                await DetectorSupport.bulkGetCwds(pids: pids)
            }
        )
    }

    init(
        baseDirectory: URL? = nil,
        recentSessionWindow: TimeInterval = 90,
        runningWindow: TimeInterval = 12,
        awaitingWindow: TimeInterval = 30,
        processCorrelationWindow: TimeInterval = 30 * 60,
        diagnostics: EnergyDiagnostics = .shared,
        environmentProvider: @escaping EnvironmentProvider,
        cwdProvider: @escaping CWDProvider
    ) {
        if let baseDirectory {
            self.baseDirectory = baseDirectory
        } else if let raw = ProcessInfo.processInfo.environment["CODEX_HOME"]?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !raw.isEmpty {
            self.baseDirectory = URL(fileURLWithPath: UsageLoaderSupport.expandedPath(raw), isDirectory: true)
        } else {
            self.baseDirectory = FileManager.default.homeDirectoryForCurrentUser
                .appendingPathComponent(".codex", isDirectory: true)
        }

        self.recentSessionWindow = recentSessionWindow
        self.runningWindow = runningWindow
        self.awaitingWindow = awaitingWindow
        self.processCorrelationWindow = processCorrelationWindow
        self.environmentProvider = environmentProvider
        self.cwdProvider = cwdProvider
        self.metadataStore = CodexSessionMetadataStore(baseDirectory: self.baseDirectory)
        self.diagnostics = diagnostics
    }

    public func detectSessions() async -> [SessionSnapshot] {
        let context = DetectorSupport.makeContext()
        return await detectSessions(context: context)
    }

    func detectSessions(
        context: DetectorSupport.DetectionContext,
        now: Date = Date()
    ) async -> [SessionSnapshot] {
        let processCandidates = await loadProcessCandidates(context: context)
        let sessionIndex = await loadSessionIndex()
        let recentIndexEntries = sessionIndex.values.filter {
            now.timeIntervalSince($0.updatedAt) <= recentSessionWindow || processCandidates.byThreadID[$0.id] != nil
        }

        var candidateIDs = Set(recentIndexEntries.map(\.id))
        candidateIDs.formUnion(processCandidates.byThreadID.keys)

        // When process candidates exist but none matched via CODEX_THREAD_ID or
        // recent index entries (common: CODEX_THREAD_ID is set after exec and invisible
        // to ps eww, and index entries expire after recentSessionWindow), scan recent
        // rollout files by CWD to discover session IDs for running processes.
        let unmatchedCWDs = processCandidates.byCwd.keys.filter { cwd in
            // A CWD is "unmatched" if no candidateID's rollout is known to use it yet.
            // At this point we haven't loaded rollouts, so check if any process at
            // this CWD was already matched by threadID.
            let processesAtCwd = processCandidates.byCwd[cwd] ?? []
            return !processesAtCwd.contains { p in
                p.threadID != nil && candidateIDs.contains(p.threadID!)
            }
        }

        if !unmatchedCWDs.isEmpty {
            let cwdMatches = scanRolloutsByCwd(cwds: Set(unmatchedCWDs))
            candidateIDs.formUnion(cwdMatches.keys)
        }

        guard !candidateIDs.isEmpty else { return [] }

        let rollouts = await loadRolloutSummaries(candidateIDs: candidateIDs, now: now)
        candidateIDs.formUnion(rollouts.keys)
        let assignedCandidates = assignedProcessCandidates(
            candidateIDs: candidateIDs,
            rollouts: rollouts,
            candidates: processCandidates,
            now: now
        )

        return candidateIDs.compactMap { id in
            makeSessionSnapshot(
                sessionID: id,
                indexEntry: sessionIndex[id],
                rollout: rollouts[id],
                processCandidate: assignedCandidates[id],
                now: now
            )
        }
    }

    // MARK: - Process correlation

    private func loadProcessCandidates(
        context: DetectorSupport.DetectionContext
    ) async -> (all: [ProcessCandidate], byThreadID: [String: ProcessCandidate], byCwd: [String: [ProcessCandidate]]) {
        let rawCandidates = context.processes.filter { entry in
            Self.isCodexAgentProcess(entry)
        }

        let cwds = await cwdProvider(rawCandidates.map(\.pid))

        var candidates: [ProcessCandidate] = []
        for process in rawCandidates {
            let environment = await environmentProvider(process.pid)
            let originHint = originHintFromEnvironment(environment["CODEX_INTERNAL_ORIGINATOR_OVERRIDE"])
            let terminalContext = await TerminalContextResolver.resolve(
                process: process,
                context: context,
                originHint: originHint
            )

            candidates.append(
                ProcessCandidate(
                    pid: process.pid,
                    ppid: process.ppid,
                    elapsedSeconds: process.elapsedSeconds,
                    cpu: process.cpu,
                    command: process.command,
                    args: process.args,
                    cwd: cwds[process.pid],
                    threadID: environment["CODEX_THREAD_ID"],
                    terminalContext: terminalContext
                )
            )
        }

        var byThreadID: [String: ProcessCandidate] = [:]
        var byCwd: [String: [ProcessCandidate]] = [:]

        for candidate in candidates {
            if let threadID = candidate.threadID, !threadID.isEmpty {
                byThreadID[threadID] = candidate
            }
            if let cwd = candidate.cwd, !cwd.isEmpty {
                byCwd[cwd, default: []].append(candidate)
            }
        }

        return (candidates, byThreadID, byCwd)
    }

    static func isCodexAgentProcess(_ entry: DetectorSupport.ProcEntry) -> Bool {
        if entry.commandName == "codex" {
            return true
        }

        let loweredArgs = entry.args.lowercased()
        if loweredArgs.contains("crashpad") ||
            loweredArgs.contains("browser_crashpad_handler") ||
            loweredArgs.contains("codex framework") {
            return false
        }

        let tokens = entry.args
            .split(whereSeparator: { $0 == " " || $0 == "\t" || $0 == "\n" })
            .prefix(4)
            .map { DetectorSupport.pathBasename(String($0)).lowercased() }
        return tokens.contains("codex")
    }

    private func assignedProcessCandidates(
        candidateIDs: Set<String>,
        rollouts: [String: RolloutSummary],
        candidates: (all: [ProcessCandidate], byThreadID: [String: ProcessCandidate], byCwd: [String: [ProcessCandidate]]),
        now: Date
    ) -> [String: ProcessCandidate] {
        var assignments: [String: ProcessCandidate] = [:]
        var usedPIDs = Set<Int32>()

        for sessionID in candidateIDs.sorted() {
            guard let direct = candidates.byThreadID[sessionID] else { continue }
            assignments[sessionID] = direct
            usedPIDs.insert(direct.pid)
        }

        var sessionIDsByCwd: [String: [String]] = [:]
        for sessionID in candidateIDs where assignments[sessionID] == nil {
            guard let cwd = rollouts[sessionID]?.cwd, !cwd.isEmpty else { continue }
            sessionIDsByCwd[cwd, default: []].append(sessionID)
        }

        for (cwd, sessionIDs) in sessionIDsByCwd {
            let availableCandidates = (candidates.byCwd[cwd] ?? [])
                .filter { !usedPIDs.contains($0.pid) }
                .sorted { lhs, rhs in
                    if lhs.elapsedSeconds == rhs.elapsedSeconds {
                        return lhs.pid < rhs.pid
                    }
                    return lhs.elapsedSeconds < rhs.elapsedSeconds
                }
            let orderedSessionIDs = sessionIDs.sorted { lhs, rhs in
                let lhsDate = correlationDate(for: rollouts[lhs])
                let rhsDate = correlationDate(for: rollouts[rhs])
                if lhsDate == rhsDate {
                    return lhs < rhs
                }
                return lhsDate > rhsDate
            }

            var remainingCandidates = availableCandidates
            for sessionID in orderedSessionIDs {
                guard let matchIndex = bestCandidateIndex(
                    for: sessionID,
                    rollout: rollouts[sessionID],
                    candidates: remainingCandidates,
                    now: now
                ) else {
                    continue
                }

                let candidate = remainingCandidates.remove(at: matchIndex)
                assignments[sessionID] = candidate
                usedPIDs.insert(candidate.pid)
            }
        }

        return assignments
    }

    // MARK: - Session index

    private func loadSessionIndex() async -> [String: SessionIndexEntry] {
        let url = baseDirectory.appendingPathComponent("session_index.jsonl", isDirectory: false)
        guard let signature = TranscriptFileIdentity.signature(for: url) else { return [:] }

        let diagnostics = diagnostics
        let entries = await Self.sessionIndexCache.value(
            for: url.path,
            signature: signature,
            parserVersion: Self.parserVersion
        ) {
            diagnostics.record(.transcriptParse)
            return Self.parseSessionIndex(url: url)
        }
        return entries ?? [:]
    }

    private static func parseSessionIndex(url: URL) -> [String: SessionIndexEntry]? {
        guard let content = try? String(contentsOf: url, encoding: .utf8) else { return nil }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            guard let date = DetectorSupport.parseISO8601(value) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid ISO8601 date")
            }
            return date
        }

        var result: [String: SessionIndexEntry] = [:]
        for line in content.split(whereSeparator: \.isNewline) {
            let raw = String(line).trimmingCharacters(in: .whitespacesAndNewlines)
            guard !raw.isEmpty, let data = raw.data(using: .utf8) else { continue }
            guard let entry = try? decoder.decode(SessionIndexEntry.self, from: data) else { continue }
            result[entry.id] = entry
        }
        return result
    }

    // MARK: - Rollout parsing

    /// Scan recent rollout files by CWD to find session IDs for running processes.
    /// Only reads the first line (session_meta) of each file to extract CWD and ID.
    /// Returns a mapping of session ID → CWD for matches.
    private func scanRolloutsByCwd(cwds: Set<String>) -> [String: String] {
        let sessionsRoot = baseDirectory.appendingPathComponent("sessions", isDirectory: true)
        let fm = FileManager.default

        // Only scan recent date directories (today + last 6 days) to limit I/O
        let calendar = Calendar.current
        let now = Date()
        var dateDirs: [URL] = []
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
            let components = calendar.dateComponents([.year, .month, .day], from: date)
            guard let year = components.year, let month = components.month, let day = components.day else { continue }
            let datePath = String(format: "%04d/%02d/%02d", year, month, day)
            dateDirs.append(sessionsRoot.appendingPathComponent(datePath, isDirectory: true))
        }

        var result: [String: String] = [:]  // sessionID → cwd

        for dateDir in dateDirs {
            guard let entries = try? fm.contentsOfDirectory(
                at: dateDir,
                includingPropertiesForKeys: [.contentModificationDateKey],
                options: [.skipsHiddenFiles]
            ) else { continue }

            // Sort by modification date, newest first
            let rolloutFiles = entries
                .filter { $0.pathExtension == "jsonl" && $0.lastPathComponent.hasPrefix("rollout-") }
                .sorted { a, b in
                    let da = (try? a.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                    let db = (try? b.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                    return da > db
                }

            for fileURL in rolloutFiles {
                guard let firstLine = readFirstLine(of: fileURL) else { continue }
                guard let data = firstLine.data(using: .utf8),
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let type = json["type"] as? String, type == "session_meta",
                      let payload = json["payload"] as? [String: Any],
                      let cwd = payload["cwd"] as? String,
                      let sid = payload["id"] as? String
                else { continue }

                // Include any rollout whose CWD matches a running process's CWD.
                // Multiple sessions may share the same CWD, so later correlation
                // assigns concrete processes after rollout summaries are loaded.
                if cwds.contains(cwd) && result[sid] == nil {
                    result[sid] = cwd
                }
            }
        }

        return result
    }

    /// Read first line of a file efficiently (up to 8 KB)
    private func readFirstLine(of url: URL) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { handle.closeFile() }

        let chunk = handle.readData(ofLength: 8192)
        guard !chunk.isEmpty else { return nil }
        guard let text = String(data: chunk, encoding: .utf8) else { return nil }

        if let newlineIndex = text.firstIndex(of: "\n") {
            return String(text[..<newlineIndex])
        }
        return text
    }

    private func loadRolloutSummaries(candidateIDs: Set<String>, now: Date) async -> [String: RolloutSummary] {
        guard !candidateIDs.isEmpty else { return [:] }

        var result = await loadRolloutSummariesFromSQLite(candidateIDs: candidateIDs)

        let sessionsRoot = baseDirectory.appendingPathComponent("sessions", isDirectory: true)
        let rolloutFiles = await Self.directoryIndexCache.rolloutFiles(
            in: sessionsRoot,
            calendar: Calendar.current,
            now: now
        )

        for fileURL in rolloutFiles {
            let filename = fileURL.lastPathComponent
            guard let matchedID = candidateIDs.first(where: { filename.contains($0) }) else { continue }
            if result[matchedID] != nil { continue }
            guard let summary = await summarizeRollout(fileURL: fileURL) else { continue }
            result[summary.id] = summary
        }

        return result
    }

    /// Returns the cached summary for an unchanged rollout file, otherwise
    /// folds newly appended lines into the cached fold state.
    private func summarizeRollout(fileURL: URL) async -> RolloutSummary? {
        guard let signature = TranscriptFileIdentity.signature(for: fileURL) else { return nil }

        let diagnostics = diagnostics
        let cached = await Self.rolloutSummaryCache.valueWithPrevious(
            for: fileURL.path,
            signature: signature,
            parserVersion: Self.parserVersion
        ) { previous in
            diagnostics.record(.transcriptParse)
            let previousValue: CodexCachedRollout? = previous ?? nil
            return Self.parseRolloutContent(fileURL: fileURL, previous: previousValue)
        }
        return cached?.foldState?.summary
    }

    /// Reads a rollout file and folds only newly appended lines into the
    /// previous fold state when the file identity is unchanged.
    private static func parseRolloutContent(
        fileURL: URL,
        previous: CodexCachedRollout?
    ) -> CodexCachedRollout? {
        guard let result = IncrementalJSONLReader.readLines(
            from: fileURL,
            state: previous?.readerState
        ) else {
            return CodexCachedRollout(foldState: previous?.foldState, readerState: previous?.readerState)
        }

        var fold = previous?.foldState ?? RolloutFoldState()
        for line in result.lines {
            let rawLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !rawLine.isEmpty, let data = rawLine.data(using: .utf8) else { continue }
            guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { continue }
            applyRolloutLine(object, to: &fold, fileURL: fileURL)
        }

        return CodexCachedRollout(foldState: fold, readerState: result.state)
    }

    /// Applies a single rollout JSON line to the running fold state.
    private static func applyRolloutLine(
        _ object: [String: Any],
        to fold: inout RolloutFoldState,
        fileURL: URL
    ) {
        let lineTimestamp = (object["timestamp"] as? String).flatMap(DetectorSupport.parseISO8601)
        let entryType = (object["type"] as? String) ?? ""
        let payload = object["payload"] as? [String: Any]

        if entryType == "session_meta",
           let payload,
           let id = payload["id"] as? String {
            var current = fold.summary ?? RolloutSummary(id: id, source: .unknown)
            current.id = id
            current.startedAt = current.startedAt ?? lineTimestamp ?? (payload["timestamp"] as? String).flatMap(DetectorSupport.parseISO8601)
            current.updatedAt = newer(current.updatedAt, lineTimestamp)
            current.cwd = current.cwd ?? payload["cwd"] as? String
            current.source = origin(from: payload["source"] as? String)
            current.originator = payload["originator"] as? String
            current.rolloutPath = fileURL.path
            fold.summary = current
            return
        }

        guard var current = fold.summary else { return }
        current.updatedAt = newer(current.updatedAt, lineTimestamp)
        current.rolloutPath = fileURL.path

        if entryType == "turn_context", let payload {
            current.cwd = current.cwd ?? payload["cwd"] as? String
        }

        if entryType == "event_msg",
           let payloadType = payload?["type"] as? String {
            switch payloadType {
            case "user_message":
                if let message = normalized(payload?["message"] as? String) {
                    current.firstUserMessage = current.firstUserMessage ?? message
                    current.lastUserMessage = message
                }
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
            case "agent_reasoning", "token_count", "plan_updated":
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
            case "task_complete", "turn_aborted", "turn_failed":
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
                current.lastTerminalTurnCompletedAt = newer(current.lastTerminalTurnCompletedAt, lineTimestamp)
                fold.inFlightToolCalls.removeAll()
            case "exec_command_begin":
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
            case "exec_command_end":
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
                if let callID = normalized(payload?["call_id"] as? String) {
                    fold.inFlightToolCalls.removeValue(forKey: callID)
                }
            default:
                break
            }
        }

        let awaitingInputSignal = isAwaitingInputSignal(
            entryType: entryType,
            payload: payload
        )

        if entryType == "response_item",
           let responseType = payload?["type"] as? String {
            switch responseType {
            case "function_call":
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
                if normalized(payload?["name"] as? String) == "update_plan" {
                    switch extractUpdatePlanRunningSummary(from: payload?["arguments"] as? String) {
                    case .ignore:
                        break
                    case .clear:
                        current.runningSummary = nil
                    case .value(let summary):
                        current.runningSummary = summary
                    }
                }
                if let callID = normalized(payload?["call_id"] as? String),
                   !awaitingInputSignal {
                    let startedAt = lineTimestamp ?? current.updatedAt
                    if let startedAt {
                        fold.inFlightToolCalls[callID] = startedAt
                    }
                }
            case "reasoning":
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
            case "function_call_output":
                current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
                if let callID = normalized(payload?["call_id"] as? String) {
                    fold.inFlightToolCalls.removeValue(forKey: callID)
                }
            case "message":
                if (payload?["role"] as? String) == "assistant" {
                    current.lastActivityAt = newer(current.lastActivityAt, lineTimestamp)
                }
            default:
                break
            }
        }

        if awaitingInputSignal {
            current.awaitingInputAt = newer(current.awaitingInputAt, lineTimestamp)
        }
        current.lastInFlightToolCallAt = fold.inFlightToolCalls.values.max()

        fold.summary = current
    }

    // MARK: - Snapshot building

    private func makeSessionSnapshot(
        sessionID: String,
        indexEntry: SessionIndexEntry?,
        rollout: RolloutSummary?,
        processCandidate: ProcessCandidate?,
        now: Date
    ) -> SessionSnapshot? {
        let persistedMetadata = metadataStore.metadata(for: sessionID)
        let updatedAt = latest(
            indexEntry?.updatedAt,
            persistedMetadata?.updatedAt,
            rollout?.updatedAt,
            rollout?.lastActivityAt,
            rollout?.lastInFlightToolCallAt,
            rollout?.lastTerminalTurnCompletedAt,
            rollout?.awaitingInputAt
        )

        guard processCandidate != nil || (updatedAt != nil && now.timeIntervalSince(updatedAt!) <= recentSessionWindow) else {
            return nil
        }

        let status = resolveStatus(
            indexEntry: indexEntry,
            rollout: rollout,
            processCandidate: processCandidate,
            now: now
        )
        let explicitTitle = Self.normalized(indexEntry?.threadName) ?? Self.normalized(persistedMetadata?.title)
        let title = explicitTitle
        let titleSource: SessionTitleSource? = explicitTitle != nil ? .explicit : nil
        let currentTask = rollout?.lastUserMessage ?? persistedMetadata?.firstUserMessage ?? explicitTitle
        let terminalContext = resolveTerminalContext(
            rollout: rollout,
            processCandidate: processCandidate
        )
        let command = command(for: processCandidate)
        let startedAt = rollout?.startedAt ?? startedAt(for: processCandidate, now: now) ?? updatedAt ?? now
        let idleSince: Date? = if status == .idle {
            latest(rollout?.lastTerminalTurnCompletedAt, rollout?.lastActivityAt, rollout?.updatedAt, indexEntry?.updatedAt)
        } else {
            nil
        }
        let statusSince = resolveStatusSince(
            status: status,
            rollout: rollout,
            indexEntry: indexEntry,
            startedAt: startedAt,
            updatedAt: updatedAt
        )

        return SessionSnapshot(
            id: "codex-session-\(sessionID)",
            tool: .codex,
            pid: processCandidate?.pid ?? 0,
            parentPID: processCandidate?.ppid,
            status: status,
            source: .sessionFile,
            startedAt: startedAt,
            updatedAt: updatedAt ?? now,
            statusSince: statusSince,
            idleSince: idleSince,
            lastOutputAt: status == .running
                ? latest(rollout?.lastInFlightToolCallAt, rollout?.lastActivityAt, updatedAt)
                : nil,
            lastInputAt: status == .awaitingInput ? (rollout?.awaitingInputAt ?? updatedAt) : nil,
            cwd: rollout?.cwd ?? persistedMetadata?.cwd ?? processCandidate?.cwd,
            command: command,
            notes: composeNotes(rollout: rollout, processCandidate: processCandidate),
            title: title,
            titleSource: titleSource,
            currentTask: currentTask,
            lastUserMessage: rollout?.lastUserMessage ?? persistedMetadata?.firstUserMessage,
            runningSummary: rollout?.runningSummary,
            terminalContext: terminalContext
        )
    }

    private func resolveStatus(
        indexEntry: SessionIndexEntry?,
        rollout: RolloutSummary?,
        processCandidate: ProcessCandidate?,
        now: Date
    ) -> ToolActivityState {
        if let awaitingInputAt = rollout?.awaitingInputAt,
           now.timeIntervalSince(awaitingInputAt) <= awaitingWindow {
            return .awaitingInput
        }

        let latestActivity = latest(rollout?.lastActivityAt, rollout?.updatedAt, indexEntry?.updatedAt)
        if let inFlightToolCallAt = rollout?.lastInFlightToolCallAt,
           processCandidate != nil || now.timeIntervalSince(inFlightToolCallAt) <= recentSessionWindow {
            return .running
        }
        if let terminalTurnCompletedAt = rollout?.lastTerminalTurnCompletedAt,
           terminalTurnCompletedAt >= (latestActivity ?? .distantPast) {
            return .idle
        }
        if let latestActivity, now.timeIntervalSince(latestActivity) <= runningWindow {
            return .running
        }

        if let processCandidate = processCandidate {
            if processCandidate.cpu >= runningCPUThreshold {
                return .running
            }
            return .idle
        }

        if let latestActivity, now.timeIntervalSince(latestActivity) <= recentSessionWindow {
            return .running
        }

        return .unknown
    }

    private func resolveStatusSince(
        status: ToolActivityState,
        rollout: RolloutSummary?,
        indexEntry: SessionIndexEntry?,
        startedAt: Date,
        updatedAt: Date?
    ) -> Date {
        switch status {
        case .awaitingInput:
            rollout?.awaitingInputAt ?? updatedAt ?? startedAt
        case .running:
            latest(
                rollout?.lastInFlightToolCallAt,
                rollout?.lastActivityAt,
                rollout?.updatedAt,
                indexEntry?.updatedAt
            ) ?? startedAt
        case .completed:
            latest(rollout?.lastTerminalTurnCompletedAt, rollout?.lastActivityAt, rollout?.updatedAt, indexEntry?.updatedAt) ?? updatedAt ?? startedAt
        case .idle:
            latest(rollout?.lastTerminalTurnCompletedAt, rollout?.lastActivityAt, rollout?.updatedAt, indexEntry?.updatedAt) ?? updatedAt ?? startedAt
        case .unknown:
            updatedAt ?? startedAt
        }
    }

    private func startedAt(for candidate: ProcessCandidate?, now: Date) -> Date? {
        guard let candidate else { return nil }
        return now.addingTimeInterval(-TimeInterval(candidate.elapsedSeconds))
    }

    private func command(for candidate: ProcessCandidate?) -> [String] {
        guard let candidate else { return ["codex"] }
        if !candidate.args.isEmpty {
            return [candidate.args]
        }
        return [candidate.command]
    }

    private func resolveTerminalContext(
        rollout: RolloutSummary?,
        processCandidate: ProcessCandidate?
    ) -> TerminalContext? {
        let fallback = desktopFallbackContext(
            rollout: rollout,
            processCandidate: processCandidate
        )
        return TerminalContextResolver.merge(
            primary: processCandidate?.terminalContext,
            fallback: fallback
        )
    }

    private func desktopFallbackContext(
        rollout: RolloutSummary?,
        processCandidate: ProcessCandidate?
    ) -> TerminalContext? {
        let rolloutLooksDesktop = rollout?.source == .desktop ||
            Self.origin(from: rollout?.originator) == .desktop
        let processLooksDesktop = processCandidate.map { candidate in
            candidate.command.localizedCaseInsensitiveContains("codex.app") ||
                candidate.args.localizedCaseInsensitiveContains("codex.app")
        } ?? false

        guard rolloutLooksDesktop || processLooksDesktop else {
            return nil
        }

        return TerminalContext(
            clientKind: .unknown,
            bundleIdentifier: "com.openai.codex",
            sessionManagerKind: .none,
            origin: .desktop
        )
    }

    private func composeNotes(
        rollout: RolloutSummary?,
        processCandidate: ProcessCandidate?
    ) -> String {
        var parts = ["codex-session-file"]
        if let rolloutPath = rollout?.rolloutPath {
            parts.append("rollout=\(rolloutPath)")
        }
        if let originator = rollout?.originator, !originator.isEmpty {
            parts.append("originator=\(originator)")
        }
        if let processCandidate {
            parts.append("pid=\(processCandidate.pid)")
        }
        return parts.joined(separator: " | ")
    }

    private func loadRolloutSummariesFromSQLite(candidateIDs: Set<String>) async -> [String: RolloutSummary] {
        let databaseURL = baseDirectory.appendingPathComponent("state_5.sqlite", isDirectory: false)
        guard FileManager.default.fileExists(atPath: databaseURL.path) else {
            return [:]
        }

        var database: OpaquePointer?
        guard sqlite3_open_v2(databaseURL.path, &database, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else {
            if let database { sqlite3_close(database) }
            return [:]
        }
        defer { sqlite3_close(database) }

        sqlite3_busy_timeout(database, 2_000)

        guard let database else { return [:] }
        let query = "SELECT rollout_path FROM threads WHERE id = ? LIMIT 1;"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(database, query, -1, &statement, nil) == SQLITE_OK else {
            return [:]
        }
        defer { sqlite3_finalize(statement) }

        var result: [String: RolloutSummary] = [:]
        for sessionID in candidateIDs {
            sqlite3_reset(statement)
            sqlite3_clear_bindings(statement)
            sqlite3_bind_text(statement, 1, sessionID, -1, Self.sqliteTransient)

            guard sqlite3_step(statement) == SQLITE_ROW,
                  let text = sqlite3_column_text(statement, 0) else {
                continue
            }

            let rolloutPath = String(cString: text)
            guard !rolloutPath.isEmpty else { continue }
            let fileURL = URL(fileURLWithPath: rolloutPath, isDirectory: false)
            guard let summary = await summarizeRollout(fileURL: fileURL) else { continue }
            result[summary.id] = summary
        }

        return result
    }

    private func latest(_ dates: Date?...) -> Date? {
        dates.compactMap { $0 }.max()
    }

    private static func newer(_ lhs: Date?, _ rhs: Date?) -> Date? {
        switch (lhs, rhs) {
        case let (lhs?, rhs?):
            return lhs > rhs ? lhs : rhs
        case let (lhs?, nil):
            return lhs
        case let (nil, rhs?):
            return rhs
        case (nil, nil):
            return nil
        }
    }

    private func bestCandidateIndex(
        for sessionID: String,
        rollout: RolloutSummary?,
        candidates: [ProcessCandidate],
        now: Date
    ) -> Int? {
        guard let sessionAnchor = processCorrelationDate(for: rollout) else {
            return nil
        }

        var bestIndex: Int?
        var bestDistance: TimeInterval?
        for (index, candidate) in candidates.enumerated() {
            let processStart = now.addingTimeInterval(-TimeInterval(candidate.elapsedSeconds))
            let distance = abs(processStart.timeIntervalSince(sessionAnchor))
            guard distance <= processCorrelationWindow else {
                continue
            }

            if let currentBestDistance = bestDistance {
                if distance < currentBestDistance {
                    bestIndex = index
                    bestDistance = distance
                }
            } else {
                bestIndex = index
                bestDistance = distance
            }
        }

        return bestIndex
    }

    private func correlationDate(for rollout: RolloutSummary?) -> Date {
        latest(
            rollout?.awaitingInputAt,
            rollout?.lastActivityAt,
            rollout?.updatedAt,
            rollout?.startedAt
        ) ?? .distantPast
    }

    private func processCorrelationDate(for rollout: RolloutSummary?) -> Date? {
        if let startedAt = rollout?.startedAt {
            return startedAt
        }

        let value = correlationDate(for: rollout)
        return value == .distantPast ? nil : value
    }

    private static func origin(from rawValue: String?) -> SessionOriginKind {
        guard let rawValue = rawValue?.lowercased(), !rawValue.isEmpty else {
            return .unknown
        }
        if rawValue.contains("cli") {
            return .cli
        }
        if rawValue.contains("desktop") || rawValue.contains("vscode") || rawValue.contains("ide") {
            return .desktop
        }
        return .unknown
    }

    private func originHintFromEnvironment(_ rawValue: String?) -> SessionOriginKind {
        guard let rawValue = rawValue?.lowercased(), !rawValue.isEmpty else {
            return .unknown
        }
        if rawValue.contains("cli") {
            return .cli
        }
        if rawValue.contains("desktop") {
            return .desktop
        }
        return .unknown
    }

    private static func normalized(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func extractUpdatePlanRunningSummary(from rawArguments: String?) -> UpdatePlanRunningSummaryResult {
        guard let rawArguments = normalized(rawArguments),
              let data = rawArguments.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let plan = json["plan"] as? [Any] else {
            return .ignore
        }

        for case let item as [String: Any] in plan {
            guard normalized(item["status"] as? String)?.lowercased() == "in_progress",
                  let step = normalized(item["step"] as? String) else {
                continue
            }
            return .value(step)
        }

        return .clear
    }

    private static func isAwaitingInputSignal(
        entryType: String,
        payload: [String: Any]?
    ) -> Bool {
        guard (entryType == "event_msg" || entryType == "response_item"),
              let payload else {
            return false
        }
        return containsAwaitingInputSignal(in: payload)
    }

    private static func containsAwaitingInputSignal(in value: Any) -> Bool {
        switch value {
        case let dictionary as [String: Any]:
            let loweredType = (dictionary["type"] as? String)?.lowercased() ?? ""
            let loweredName = (dictionary["name"] as? String)?.lowercased() ?? ""

            if loweredType == "question" || loweredType == "permissionrequest" {
                return true
            }
            if loweredName.contains("request_user_input") ||
                loweredName.contains("ask_user_question") ||
                loweredName.contains("permissionrequest") ||
                loweredName.contains("exitplanmode") {
                return true
            }

            return dictionary.values.contains { containsAwaitingInputSignal(in: $0) }

        case let array as [Any]:
            return array.contains { containsAwaitingInputSignal(in: $0) }

        default:
            return false
        }
    }
}

/// Caches the flat list of rollout files under the Codex sessions root.
///
/// The index is rebuilt only when the recent date directories' modification
/// metadata changes (new or removed rollout files). Content changes are handled
/// by the per-file summary cache, not this index.
private actor CodexDirectoryIndexCache {
    private struct Fingerprint: Equatable {
        var dateDirMtimes: [String: Date]
    }

    private struct IndexEntry {
        var fingerprint: Fingerprint
        var rolloutFiles: [URL]
    }

    private var entries: [String: IndexEntry] = [:]

    func rolloutFiles(in root: URL, calendar: Calendar, now: Date) -> [URL] {
        let key = root.path
        let fingerprint = Self.computeFingerprint(in: root, calendar: calendar, now: now)
        if let entry = entries[key], entry.fingerprint == fingerprint {
            return entry.rolloutFiles
        }

        let files = Self.enumerateRolloutFiles(in: root, calendar: calendar, now: now)
        entries[key] = IndexEntry(fingerprint: fingerprint, rolloutFiles: files)
        return files
    }

    func invalidate(root: URL? = nil) {
        if let root {
            entries.removeValue(forKey: root.path)
        } else {
            entries.removeAll()
        }
    }

    private static func dateDirectories(in root: URL, calendar: Calendar, now: Date) -> [URL] {
        var dirs: [URL] = []
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }
            let components = calendar.dateComponents([.year, .month, .day], from: date)
            guard let year = components.year, let month = components.month, let day = components.day else { continue }
            let datePath = String(format: "%04d/%02d/%02d", year, month, day)
            dirs.append(root.appendingPathComponent(datePath, isDirectory: true))
        }
        return dirs
    }

    private static func computeFingerprint(in root: URL, calendar: Calendar, now: Date) -> Fingerprint {
        var mtimes: [String: Date] = [:]
        for dir in dateDirectories(in: root, calendar: calendar, now: now) {
            guard let attributes = try? FileManager.default.attributesOfItem(atPath: dir.path),
                  let mtime = attributes[.modificationDate] as? Date else {
                continue
            }
            mtimes[dir.path] = mtime
        }
        return Fingerprint(dateDirMtimes: mtimes)
    }

    private static func enumerateRolloutFiles(in root: URL, calendar: Calendar, now: Date) -> [URL] {
        var files: [URL] = []
        for dir in dateDirectories(in: root, calendar: calendar, now: now) {
            guard let entries = try? FileManager.default.contentsOfDirectory(
                at: dir,
                includingPropertiesForKeys: nil,
                options: [.skipsHiddenFiles]
            ) else {
                continue
            }
            files.append(contentsOf: entries.filter {
                $0.pathExtension == "jsonl" && $0.lastPathComponent.hasPrefix("rollout-")
            })
        }
        return files
    }
}
