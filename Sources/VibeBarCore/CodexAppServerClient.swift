import Foundation

public enum CodexAppServerError: LocalizedError, Sendable, Equatable {
    case alreadyStarted
    case notStarted
    case invalidResponse
    case remote(String)

    public var errorDescription: String? {
        switch self {
        case .alreadyStarted: return "Codex app-server 已经启动"
        case .notStarted: return "Codex app-server 尚未启动"
        case .invalidResponse: return "Codex app-server 返回了无效响应"
        case .remote(let message): return "Codex app-server 请求失败: \(message)"
        }
    }
}

public final class CodexAppServerClient: @unchecked Sendable {
    public typealias MessageHandler = @Sendable (CodexRPCMessage) -> Void

    private let executable: String
    private let arguments: [String]
    private let queue = DispatchQueue(label: "vibebar.codex.app-server")
    private var process: Process?
    private var input: FileHandle?
    private var output: FileHandle?
    private var nextID = 0
    private var frameDecoder = CodexJSONLFrameDecoder()
    private var pending: [Int: CheckedContinuation<Data, Error>] = [:]
    private var messageHandler: MessageHandler?

    public init(executable: String = "codex", arguments: [String] = ["app-server"]) {
        self.executable = executable
        self.arguments = arguments
    }

    public var processIdentifier: Int32? {
        queue.sync { process?.processIdentifier }
    }

    public func start(messageHandler: MessageHandler? = nil) throws {
        try queue.sync {
            guard process == nil else { throw CodexAppServerError.alreadyStarted }

            let process = Process()
            process.executableURL = URL(fileURLWithPath: executable)
            process.arguments = arguments

            let stdin = Pipe()
            let stdout = Pipe()
            process.standardInput = stdin
            process.standardOutput = stdout
            process.standardError = FileHandle.nullDevice
            self.messageHandler = messageHandler
            self.input = stdin.fileHandleForWriting
            self.output = stdout.fileHandleForReading

            stdout.fileHandleForReading.readabilityHandler = { [weak self] handle in
                let data = handle.availableData
                guard !data.isEmpty else { return }
                self?.receive(data)
            }
            process.terminationHandler = { [weak self] _ in
                self?.queue.async {
                    self?.process = nil
                    self?.finishPending(with: CodexAppServerError.notStarted)
                }
            }

            try process.run()
            self.process = process
        }
    }

    public func stop() {
        queue.sync {
            output?.readabilityHandler = nil
            try? input?.close()
            try? output?.close()
            if process?.isRunning == true {
                process?.terminate()
            }
            process = nil
            input = nil
            output = nil
            finishPending(with: CodexAppServerError.notStarted)
        }
    }

    public func request(method: String, params: Data? = nil) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            queue.async { [weak self] in
                guard let self, self.process != nil, let input = self.input else {
                    continuation.resume(throwing: CodexAppServerError.notStarted)
                    return
                }
                let id = self.nextID
                self.nextID += 1
                self.pending[id] = continuation
                let payload = self.requestData(method: method, params: params, id: id)
                do {
                    try input.write(contentsOf: payload)
                } catch {
                    self.pending.removeValue(forKey: id)
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func sendNotification(method: String, params: Data? = nil) throws {
        try queue.sync {
            guard let input, process != nil else { throw CodexAppServerError.notStarted }
            try input.write(contentsOf: requestData(method: method, params: params, id: nil))
        }
    }

    public func startThread(cwd: String? = nil) async throws -> Data {
        var params: [String: Any] = [:]
        if let cwd, !cwd.isEmpty {
            params["cwd"] = cwd
        }
        let data = try JSONSerialization.data(withJSONObject: params, options: [.sortedKeys])
        return try await request(method: "thread/start", params: data)
    }

    public func respond(to requestID: Int, result: Data? = nil, error: Data? = nil) throws {
        try queue.sync {
            guard let input, process != nil else { throw CodexAppServerError.notStarted }
            var object: [String: Any] = ["id": requestID]
            if let result, let value = try? JSONSerialization.jsonObject(with: result) {
                object["result"] = value
            } else if let error, let value = try? JSONSerialization.jsonObject(with: error) {
                object["error"] = value
            } else {
                object["result"] = NSNull()
            }
            var data = (try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])) ?? Data()
            data.append(0x0A)
            try input.write(contentsOf: data)
        }
    }

    private func requestData(method: String, params: Data?, id: Int?) -> Data {
        var object: [String: Any] = ["method": method]
        if let id { object["id"] = id }
        if let params, let value = try? JSONSerialization.jsonObject(with: params) {
            object["params"] = value
        }
        var data = (try? JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])) ?? Data()
        data.append(0x0A)
        return data
    }

    private func receive(_ data: Data) {
        queue.async { [weak self] in
            guard let self else { return }
            for message in self.frameDecoder.append(data) {
                switch message {
                case .response(let response):
                    guard let continuation = self.pending.removeValue(forKey: response.id) else { continue }
                    if let error = response.error {
                        continuation.resume(throwing: CodexAppServerError.remote(String(decoding: error, as: UTF8.self)))
                    } else if let result = response.result {
                        continuation.resume(returning: result)
                    } else {
                        continuation.resume(returning: Data("null".utf8))
                    }
                case .notification, .serverRequest:
                    self.messageHandler?(message)
                }
            }
        }
    }

    private func finishPending(with error: Error) {
        for continuation in pending.values {
            continuation.resume(throwing: error)
        }
        pending.removeAll()
    }
}
