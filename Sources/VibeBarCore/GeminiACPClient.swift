import Foundation

public final class GeminiACPClient: @unchecked Sendable {
    public typealias RequestHandler = @Sendable (GeminiACPRequest) -> Data?

    private let executable: String
    private let queue = DispatchQueue(label: "vibebar.gemini.acp")
    private var process: Process?
    private var input: FileHandle?
    private var output: FileHandle?
    private var decoder = GeminiACPFrameDecoder()
    private var nextID = 0
    private var handler: RequestHandler?

    public init(executable: String = "gemini") {
        self.executable = executable
    }

    public func start(handler: RequestHandler? = nil) throws {
        try queue.sync {
            guard process == nil else { return }
            let process = Process()
            process.executableURL = URL(fileURLWithPath: executable)
            process.arguments = ["--acp"]
            let stdin = Pipe()
            let stdout = Pipe()
            process.standardInput = stdin
            process.standardOutput = stdout
            process.standardError = FileHandle.nullDevice
            self.handler = handler
            self.input = stdin.fileHandleForWriting
            self.output = stdout.fileHandleForReading
            stdout.fileHandleForReading.readabilityHandler = { [weak self] handle in
                let data = handle.availableData
                guard !data.isEmpty else { return }
                self?.receive(data)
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
            if process?.isRunning == true { process?.terminate() }
            process = nil
            input = nil
            output = nil
        }
    }

    public func send(method: String, params: Data? = nil) throws {
        try queue.sync {
            guard let input, process != nil else { return }
            var object: [String: Any] = ["method": method, "id": nextID]
            nextID += 1
            if let params, let value = try? JSONSerialization.jsonObject(with: params) { object["params"] = value }
            var data = try JSONSerialization.data(withJSONObject: object, options: [.sortedKeys])
            data.append(0x0A)
            try input.write(contentsOf: data)
        }
    }

    public func respond(to request: GeminiACPRequest, result: Data) throws {
        guard let id = request.id else { return }
        try queue.sync {
            guard let input, process != nil,
                  let value = try? JSONSerialization.jsonObject(with: result) else { return }
            var data = try JSONSerialization.data(withJSONObject: ["id": id, "result": value], options: [.sortedKeys])
            data.append(0x0A)
            try input.write(contentsOf: data)
        }
    }

    private func receive(_ data: Data) {
        queue.async { [weak self] in
            guard let self else { return }
            for message in self.decoder.append(data) {
                if case .request(let request) = message, let response = self.handler?(request) {
                    guard let id = request.id,
                          let value = try? JSONSerialization.jsonObject(with: response) else {
                        continue
                    }
                    var reply = try? JSONSerialization.data(
                        withJSONObject: ["id": id, "result": value],
                        options: [.sortedKeys]
                    )
                    reply?.append(0x0A)
                    if let reply {
                        try? self.input?.write(contentsOf: reply)
                    }
                }
            }
        }
    }
}
