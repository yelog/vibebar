import Foundation

public enum OpenCodeEventStreamState: Sendable, Equatable {
    case disconnected
    case connecting
    case connected
    case disposed
}

public actor OpenCodeEventStream {
    public typealias EventHandler = @Sendable (ServerSentEvent) async -> Void
    public typealias StateHandler = @Sendable (OpenCodeEventStreamState) async -> Void

    private let url: URL
    private let session: URLSession
    private let eventHandler: EventHandler
    private let stateHandler: StateHandler?
    private var task: Task<Void, Never>?
    private var parser = ServerSentEventParser()

    public init(
        url: URL,
        session: URLSession = .shared,
        eventHandler: @escaping EventHandler,
        stateHandler: StateHandler? = nil
    ) {
        self.url = url
        self.session = session
        self.eventHandler = eventHandler
        self.stateHandler = stateHandler
    }

    public func start() {
        guard task == nil else { return }
        task = Task { [weak self] in
            await self?.run()
        }
    }

    public func stop() {
        task?.cancel()
        task = nil
        parser = ServerSentEventParser()
        Task { [stateHandler] in
            await stateHandler?(.disconnected)
        }
    }

    public func feed(_ data: Data) async {
        for event in parser.append(data) {
            await eventHandler(event)
        }
    }

    private func run() async {
        await stateHandler?(.connecting)
        var request = URLRequest(url: url)
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 30

        do {
            let (bytes, response) = try await session.bytes(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode) else {
                await stateHandler?(.disconnected)
                return
            }
            await stateHandler?(.connected)
            for try await line in bytes.lines {
                guard !Task.isCancelled else { return }
                await feed(Data((line + "\n").utf8))
            }
            if let event = parser.finish() {
                await eventHandler(event)
            }
            await stateHandler?(.disconnected)
        } catch is CancellationError {
            await stateHandler?(.disconnected)
        } catch {
            await stateHandler?(.disconnected)
        }
    }
}
