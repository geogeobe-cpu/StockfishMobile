import Foundation
import ChessKitEngine

@MainActor
final class EngineService: ObservableObject {
    @Published var bestMove: String = "-"
    @Published var evalText: String = "0.0"
    @Published var status: String = "Idle"

    private let engine = Engine(type: .stockfish)
    private var listenTask: Task<Void, Never>?

    func start(evalFileName: String? = nil, smallEvalFileName: String? = nil) async {
        status = "Starting..."
        engine.start()

        listenTask?.cancel()
        listenTask = Task {
            guard let stream = await engine.responseStream else { return }
            for await response in stream {
                if case let .info(info) = response {
                    if let pv = info.pv?.first {
                        self.bestMove = pv
                    }
                    if let score = info.score {
                        self.evalText = "\(score)"
                    }
                }
            }
        }

        if let name = evalFileName,
           let url = Bundle.main.url(forResource: name, withExtension: "nnue") {
            await engine.send(command: .setoption(id: "EvalFile", value: url.path))
        }
        if let smallName = smallEvalFileName,
           let smallURL = Bundle.main.url(forResource: smallName, withExtension: "nnue") {
            await engine.send(command: .setoption(id: "EvalFileSmall", value: smallURL.path))
        }

        status = "Ready"
    }

    func analyze(fen: String, depth: Int = 15) async {
        guard await engine.isRunning else {
            status = "Engine not running"
            return
        }
        status = "Analyzing (d\(depth))..."
        await engine.send(command: .stop)
        await engine.send(command: .position(.fen(fen)))
        await engine.send(command: .go(depth: depth))
    }

    func stop() async {
        await engine.send(command: .stop)
        status = "Stopped"
    }
}
