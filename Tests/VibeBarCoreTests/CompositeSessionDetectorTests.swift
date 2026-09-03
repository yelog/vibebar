import Foundation
import Testing
@testable import VibeBarCore

@Test func eventRefreshesShareProcessSnapshotWithinTTLAndManualRefreshIsFresh() async {
    let lock = NSLock()
    var snapshotCount = 0
    DetectorSupport.setProcessListProviderForTesting {
        lock.lock()
        snapshotCount += 1
        lock.unlock()
        return [
            DetectorSupport.ProcEntry(
                pid: 1,
                ppid: 0,
                tty: nil,
                state: "S",
                cpu: 0,
                elapsedSeconds: 10,
                command: "claude",
                args: "claude"
            ),
        ]
    }
    defer { DetectorSupport.setProcessListProviderForTesting(nil) }

    let eventDetector = CompositeSessionDetector(
        codexSessionEnabled: false,
        openCodeHTTPEnabled: false,
        geminiTranscriptEnabled: false,
        claudeTranscriptEnabled: false,
        processScanTools: [],
        processSnapshotTTL: 30
    )

    _ = await eventDetector.detectSessions()
    _ = await eventDetector.detectSessions()
    #expect(snapshotCount == 1)

    let manualDetector = CompositeSessionDetector(
        codexSessionEnabled: false,
        openCodeHTTPEnabled: false,
        geminiTranscriptEnabled: false,
        claudeTranscriptEnabled: false,
        processScanTools: [],
        processSnapshotTTL: 0
    )
    _ = await manualDetector.detectSessions()
    #expect(snapshotCount == 2)
}

@Test func compositeDetectorKeepsCodexProcessFallbackForUnmatchedLiveProcesses() async {
    let detector = CompositeSessionDetector(
        codexSessionEnabled: true,
        openCodeHTTPEnabled: false,
        geminiTranscriptEnabled: false,
        claudeTranscriptEnabled: false,
        processScanTools: [.codex],
        codexSessionProvider: { _ in
            [
                SessionSnapshot(
                    id: "codex-session-known",
                    tool: .codex,
                    pid: 101,
                    status: .idle,
                    source: .sessionFile,
                    startedAt: Date(timeIntervalSince1970: 1_700_000_000),
                    updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
                    cwd: "/Users/test/project-a",
                    command: ["codex"],
                    title: "已关联会话"
                ),
            ]
        },
        processScanProvider: { _, tools in
            #expect(tools == Set([.codex]))
            return [
                SessionSnapshot(
                    id: "ps-101",
                    tool: .codex,
                    pid: 101,
                    status: .idle,
                    source: .processScan,
                    startedAt: Date(timeIntervalSince1970: 1_700_000_000),
                    updatedAt: Date(timeIntervalSince1970: 1_700_000_090),
                    cwd: "/Users/test/project-a",
                    command: ["codex"]
                ),
                SessionSnapshot(
                    id: "ps-202",
                    tool: .codex,
                    pid: 202,
                    status: .idle,
                    source: .processScan,
                    startedAt: Date(timeIntervalSince1970: 1_700_000_000),
                    updatedAt: Date(timeIntervalSince1970: 1_700_000_080),
                    cwd: "/Users/test/project-b",
                    command: ["codex"]
                ),
            ]
        }
    )

    let sessions = await detector.detectSessions(context: DetectorSupport.DetectionContext(processes: []))

    #expect(Set(sessions.map(\.pid)) == Set([101, 202]))
    #expect(sessions.contains { $0.id == "codex-session-known" })
    #expect(sessions.contains { $0.id == "ps-202" })
}

@Test func processScanDoesNotInferActivityFromCpu() async {
    let scanner = ProcessScanner(allowedTools: [.claudeCode])
    let sessions = await scanner.scan(
        now: Date(timeIntervalSince1970: 1_700_000_000),
        context: DetectorSupport.DetectionContext(processes: [
            DetectorSupport.ProcEntry(
                pid: 701,
                ppid: 1,
                tty: nil,
                state: "R",
                cpu: 12.0,
                elapsedSeconds: 10,
                command: "claude",
                args: "claude"
            ),
        ])
    )

    #expect(sessions.count == 1)
    #expect(sessions.first?.status == .unknown)
    #expect(sessions.first?.source == .processScan)
}

@Test func mergeGroupRetainsTerminalContextFromLowerPriorityCandidate() {
    let detector = CompositeSessionDetector()
    let httpSession = SessionSnapshot(
        id: "opencode-http-abc",
        tool: .opencode,
        pid: 25022,
        status: .idle,
        source: .processScan,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
        cwd: "/Users/test/project",
        command: ["opencode"],
        title: "HTTP Session",
        currentTask: "查看 Redis 连接问题"
    )
    let processSession = SessionSnapshot(
        id: "ps-25022",
        tool: .opencode,
        pid: 25022,
        status: .idle,
        source: .processScan,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_090),
        cwd: "/Users/test/project",
        command: ["opencode"],
        terminalContext: TerminalContext(
            clientKind: .kitty,
            bundleIdentifier: "net.kovidgoyal.kitty",
            tty: "ttys014",
            sessionManagerKind: .none,
            origin: .cli
        )
    )

    let merged = detector.mergeGroup([httpSession, processSession])

    #expect(merged?.id == "opencode-http-abc")
    #expect(merged?.title == "HTTP Session")
    #expect(merged?.currentTask == "查看 Redis 连接问题")
    #expect(merged?.terminalContext?.clientKind == .kitty)
    #expect(merged?.terminalContext?.bundleIdentifier == "net.kovidgoyal.kitty")
}

@Test func mergeGroupKeepsPluginStatusOverTranscriptFallback() {
    let detector = CompositeSessionDetector()
    let pluginSession = SessionSnapshot(
        id: "plugin-claude-plugin-session",
        tool: .claudeCode,
        pid: 500,
        status: .running,
        source: .plugin,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
        statusSince: Date(timeIntervalSince1970: 1_700_000_100),
        cwd: "/Users/test/project",
        command: ["claude"],
        currentTask: "正在执行工具"
    )
    let transcriptSession = SessionSnapshot(
        id: "claude-transcript-500",
        tool: .claudeCode,
        pid: 500,
        status: .idle,
        source: .transcriptFile,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_200),
        statusSince: Date(timeIntervalSince1970: 1_700_000_200),
        idleSince: Date(timeIntervalSince1970: 1_700_000_200),
        cwd: "/Users/test/project",
        command: ["claude"],
        title: "补充标题"
    )

    let merged = detector.mergeGroup([pluginSession, transcriptSession])

    #expect(merged?.status == .running)
    #expect(merged?.statusSince == pluginSession.statusSince)
    #expect(merged?.idleSince == nil)
    #expect(merged?.currentTask == "正在执行工具")
    #expect(merged?.title == "补充标题")
}

@Test func mergeGroupKeepsPluginAwaitingStatusOverUnknownProcessFallback() {
    let detector = CompositeSessionDetector()
    let pluginSession = SessionSnapshot(
        id: "plugin-opencode-plugin-session",
        tool: .opencode,
        pid: 501,
        status: .awaitingInput,
        source: .plugin,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
        statusSince: Date(timeIntervalSince1970: 1_700_000_100),
        cwd: "/Users/test/project",
        command: ["opencode"],
        pendingInteractionID: "interaction-1"
    )
    let processSession = SessionSnapshot(
        id: "ps-501",
        tool: .opencode,
        pid: 501,
        status: .unknown,
        source: .processScan,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_200),
        cwd: "/Users/test/project",
        command: ["opencode"],
        terminalContext: TerminalContext(
            clientKind: .kitty,
            bundleIdentifier: "net.kovidgoyal.kitty",
            tty: "ttys015",
            sessionManagerKind: .none,
            origin: .cli
        )
    )

    let merged = detector.mergeGroup([pluginSession, processSession])

    #expect(merged?.status == .awaitingInput)
    #expect(merged?.pendingInteractionID == "interaction-1")
    #expect(merged?.terminalContext?.clientKind == .kitty)
}

@Test func mergeGroupKeepsStatusEvidenceAtomicWhenProviderStateIsAdopted() {
    let detector = CompositeSessionDetector()
    let provider = SessionSnapshot(
        id: "opencode-http-provider",
        tool: .opencode,
        pid: 502,
        status: .idle,
        source: .sessionFile,
        statusConfidence: .reliable,
        statusEvidence: .providerProtocol,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_200),
        statusSince: Date(timeIntervalSince1970: 1_700_000_200),
        idleSince: Date(timeIntervalSince1970: 1_700_000_200),
        cwd: "/Users/test/project",
        command: ["opencode"],
        title: "Provider state"
    )
    let processFallback = SessionSnapshot(
        id: "ps-502",
        tool: .opencode,
        pid: 502,
        status: .unknown,
        source: .processScan,
        statusConfidence: .unknown,
        statusEvidence: .processLiveness,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_210),
        cwd: "/Users/test/project",
        command: ["opencode"]
    )

    let merged = detector.mergeGroup([provider, processFallback])

    #expect(merged?.status == .idle)
    #expect(merged?.statusConfidence == .reliable)
    #expect(merged?.statusEvidence == .providerProtocol)
    #expect(merged?.statusSince == provider.statusSince)
    #expect(merged?.idleSince == provider.idleSince)
}

@Test func compositeDetectorReturnsOneSessionForDuplicateLogicalIDAcrossProcesses() async throws {
    let detector = CompositeSessionDetector(
        codexSessionEnabled: false,
        openCodeHTTPEnabled: true,
        geminiTranscriptEnabled: false,
        claudeTranscriptEnabled: false,
        processScanTools: [],
        openCodeSessionProvider: { _ in
            [
                SessionSnapshot(
                    id: "opencode-http-ses-shared",
                    tool: .opencode,
                    pid: 101,
                    status: .idle,
                    source: .sessionFile,
                    startedAt: Date(timeIntervalSince1970: 1_700_000_000),
                    updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
                    cwd: "/Users/test/project",
                    command: ["opencode"],
                    title: "Shared session"
                ),
                SessionSnapshot(
                    id: "opencode-http-ses-shared",
                    tool: .opencode,
                    pid: 202,
                    status: .idle,
                    source: .sessionFile,
                    startedAt: Date(timeIntervalSince1970: 1_700_000_000),
                    updatedAt: Date(timeIntervalSince1970: 1_700_000_090),
                    cwd: "/Users/test/project",
                    command: ["opencode"]
                ),
            ]
        }
    )

    let sessions = await detector.detectSessions(
        context: DetectorSupport.DetectionContext(processes: [])
    )

    let session = try #require(sessions.first)
    #expect(sessions.count == 1)
    #expect(session.id == "opencode-http-ses-shared")
    #expect(session.title == "Shared session")
    #expect(Set(sessions.map(\.id)).count == sessions.count)
}

@Test func compositeDetectorKeepsTranscriptProcessFallbackWhenTerminalContextMissing() async throws {
    let detector = CompositeSessionDetector(
        codexSessionEnabled: false,
        openCodeHTTPEnabled: false,
        geminiTranscriptEnabled: false,
        claudeTranscriptEnabled: true,
        processScanTools: [.claudeCode],
        claudeSessionProvider: { _ in
            [
                SessionSnapshot(
                    id: "claude-transcript-501",
                    tool: .claudeCode,
                    pid: 501,
                    status: .idle,
                    source: .transcriptFile,
                    startedAt: Date(timeIntervalSince1970: 1_700_000_000),
                    updatedAt: Date(timeIntervalSince1970: 1_700_000_100),
                    cwd: "/Users/test/project",
                    command: ["claude"],
                    title: "Claude transcript"
                ),
            ]
        },
        processScanProvider: { _, tools in
            #expect(tools == Set([.claudeCode]))
            return [
                SessionSnapshot(
                    id: "ps-501",
                    tool: .claudeCode,
                    pid: 501,
                    status: .idle,
                    source: .processScan,
                    startedAt: Date(timeIntervalSince1970: 1_700_000_000),
                    updatedAt: Date(timeIntervalSince1970: 1_700_000_090),
                    cwd: "/Users/test/project",
                    command: ["claude"],
                    terminalContext: TerminalContext(
                        clientKind: .kitty,
                        bundleIdentifier: "net.kovidgoyal.kitty",
                        tty: "ttys014",
                        sessionManagerKind: .none,
                        origin: .cli
                    )
                ),
            ]
        }
    )

    let sessions = await detector.detectSessions(context: DetectorSupport.DetectionContext(processes: []))

    let session = try #require(sessions.first)
    #expect(session.id == "claude-transcript-501")
    #expect(session.title == "Claude transcript")
    #expect(session.terminalContext?.clientKind == .kitty)
}

@Test func selectBestPrefersRicherSessionWhenPriorityMatches() {
    let detector = CompositeSessionDetector()
    let plain = SessionSnapshot(
        id: "ps-1",
        tool: .claudeCode,
        pid: 1,
        status: .idle,
        source: .processScan,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_010),
        cwd: "/Users/test/project",
        command: ["claude"]
    )
    let rich = SessionSnapshot(
        id: "ps-1-rich",
        tool: .claudeCode,
        pid: 1,
        status: .idle,
        source: .processScan,
        startedAt: Date(timeIntervalSince1970: 1_700_000_000),
        updatedAt: Date(timeIntervalSince1970: 1_700_000_010),
        cwd: "/Users/test/project",
        command: ["claude"],
        title: "修复问题",
        terminalContext: TerminalContext(
            clientKind: .ghostty,
            bundleIdentifier: "com.mitchellh.ghostty",
            tty: "ttys006",
            sessionManagerKind: .zellij,
            sessionManagerSessionID: "dev",
            sessionManagerPaneID: "3",
            origin: .cli
        )
    )

    let best = detector.selectBest(from: [plain, rich])

    #expect(best?.id == "ps-1-rich")
    #expect(detector.richnessScore(for: rich) > detector.richnessScore(for: plain))
}
