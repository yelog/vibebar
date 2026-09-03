import Foundation

public enum AgentStatusDiagnostic: String, Sendable, CaseIterable {
    case adapterConnected
    case adapterDisconnected
    case unknownEvent
    case staleStatusCorrected
    case weakerStatusRejected
    case interactionExpired
    case duplicateInteraction
    case capabilityDisabled
}

/// Bounded, payload-free counters for diagnosing provider state transitions.
public final class AgentStatusDiagnostics: @unchecked Sendable {
    public static let shared = AgentStatusDiagnostics()

    private let lock = NSLock()
    private var counts: [AgentStatusDiagnostic: Int] = [:]

    public init() {}

    public func record(_ diagnostic: AgentStatusDiagnostic) {
        lock.lock()
        counts[diagnostic, default: 0] += 1
        lock.unlock()
    }

    public func count(for diagnostic: AgentStatusDiagnostic) -> Int {
        lock.lock()
        defer { lock.unlock() }
        return counts[diagnostic] ?? 0
    }

    public func reset() {
        lock.lock()
        counts.removeAll()
        lock.unlock()
    }
}
