import SwiftUI

struct ContentView: View {
    @StateObject private var engine = EngineService()
    @State private var fen = "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"
    @State private var depth: Double = 15

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                TextField("FEN string", text: $fen)
                    .textFieldStyle(.roundedBorder)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                HStack {
                    Text("Depth: \(Int(depth))")
                    Slider(value: $depth, in: 5...24, step: 1)
                }

                HStack(spacing: 12) {
                    Button("Analyze") {
                        Task { await engine.analyze(fen: fen, depth: Int(depth)) }
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Stop") {
                        Task { await engine.stop() }
                    }
                    .buttonStyle(.bordered)
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Status: \(engine.status)")
                    Text("Best Move: \(engine.bestMove)")
                        .font(.title2.bold())
                    Text("Eval: \(engine.evalText)")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                Spacer()
            }
            .padding()
            .navigationTitle("Stockfish Mobile")
            .task {
                // Match these filenames to the .nnue files bundled in your app
                await engine.start(evalFileName: "nn-1111cefa1111", smallEvalFileName: "nn-37f18f62d772")
            }
        }
    }
}
