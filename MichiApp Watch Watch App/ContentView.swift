import SwiftUI

struct ContentView: View {
    private let winningLines = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8],
        [0, 3, 6], [1, 4, 7], [2, 5, 8],
        [0, 4, 8], [2, 4, 6]
    ]

    @State private var board = Array(repeating: "", count: 9)
    @State private var currentPlayer = "X"
    @State private var winner = ""
    @State private var xScore = 0
    @State private var oScore = 0

    private var isDraw: Bool {
        winner.isEmpty && !board.contains("")
    }

    private var statusText: String {
        if !winner.isEmpty { return "¡Gana \(winner)!" }
        if isDraw { return "Empate" }
        return "Turno: \(currentPlayer)"
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Label("\(xScore)", systemImage: "xmark")
                    .foregroundStyle(.blue)
                Spacer()
                Text(statusText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer()
                Label("\(oScore)", systemImage: "circle")
                    .foregroundStyle(.red)
            }
            .font(.caption2.weight(.bold))

            GeometryReader { geometry in
                let side = max((min(geometry.size.width, geometry.size.height) - 8) / 3, 0)

                VStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 4) {
                            ForEach(0..<3, id: \.self) { column in
                                cell(at: row * 3 + column, side: side)
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            HStack {
                Button("Nueva", action: newRound)
                Button("Reiniciar", action: resetScores)
            }
            .font(.caption2)
            .controlSize(.mini)
        }
    }

    private func cell(at index: Int, side: CGFloat) -> some View {
        Button {
            playMove(at: index)
        } label: {
            Text(board[index])
                .font(.system(size: side * 0.6, weight: .bold, design: .rounded))
                .foregroundStyle(board[index] == "X" ? Color.blue : Color.red)
                .frame(width: side, height: side)
                .background(Color.gray.opacity(0.25), in: RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Casilla \(index + 1), \(board[index].isEmpty ? "vacía" : board[index])")
    }

    private func playMove(at index: Int) {
        guard board[index].isEmpty, winner.isEmpty else { return }
        board[index] = currentPlayer

        if winningLines.contains(where: { line in line.allSatisfy { board[$0] == currentPlayer } }) {
            winner = currentPlayer
            if winner == "X" { xScore += 1 } else { oScore += 1 }
            return
        }

        currentPlayer = currentPlayer == "X" ? "O" : "X"
    }

    private func newRound() {
        board = Array(repeating: "", count: 9)
        currentPlayer = "X"
        winner = ""
    }

    private func resetScores() {
        newRound()
        xScore = 0
        oScore = 0
    }
}

#Preview {
    ContentView()
}
