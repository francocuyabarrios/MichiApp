//
//  ContentView.swift
//  MichiApp
//
//  Created by Franco Cuya on 20/05/26.
//

import SwiftUI

struct ContentView: View {
    private enum Player: String {
        case x = "X"
        case o = "O"

        var next: Player {
            self == .x ? .o : .x
        }

        var color: Color {
            self == .x ? .blue : .pink
        }
    }

    private let winningLines = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8],
        [0, 3, 6], [1, 4, 7], [2, 5, 8],
        [0, 4, 8], [2, 4, 6]
    ]

    @State private var board: [Player?] = Array(repeating: nil, count: 9)
    @State private var currentPlayer: Player = .x
    @State private var winner: Player?
    @State private var isDraw = false
    @State private var xScore = 0
    @State private var oScore = 0

    private var gameIsOver: Bool {
        winner != nil || isDraw
    }

    private var statusText: String {
        if let winner {
            return "¡Gana el jugador \(winner.rawValue)!"
        }

        if isDraw {
            return "Empate"
        }

        return "Turno del jugador \(currentPlayer.rawValue)"
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.background, AppTheme.secondaryBackground],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                VStack(spacing: 8) {
                    Text("MichiApp")
                        .font(.largeTitle.weight(.bold))

                    Text(statusText)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(winner?.color ?? .secondary)
                        .frame(height: 28)
                }

                HStack(spacing: 14) {
                    ScoreView(title: "Jugador X", score: xScore, color: .blue)
                    ScoreView(title: "Jugador O", score: oScore, color: .pink)
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                    ForEach(0..<9, id: \.self) { index in
                        Button {
                            playMove(at: index)
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(AppTheme.tileBackground)
                                    .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)

                                Text(board[index]?.rawValue ?? "")
                                    .font(.system(size: 52, weight: .bold, design: .rounded))
                                    .foregroundStyle(board[index]?.color ?? .primary)
                            }
                            .aspectRatio(1, contentMode: .fit)
                        }
                        .buttonStyle(.plain)
                        .disabled(board[index] != nil || gameIsOver)
                        .accessibilityLabel(cellAccessibilityLabel(for: index))
                    }
                }
                .frame(maxWidth: 360)

                HStack(spacing: 12) {
                    Button {
                        resetBoard()
                    } label: {
                        Label("Nueva ronda", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button {
                        resetScores()
                    } label: {
                        Label("Reiniciar", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                .frame(maxWidth: 360)
            }
            .padding(24)
        }
    }

    private func playMove(at index: Int) {
        guard board[index] == nil, !gameIsOver else { return }

        withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
            board[index] = currentPlayer
        }

        if hasWon(currentPlayer) {
            winner = currentPlayer
            if currentPlayer == .x {
                xScore += 1
            } else {
                oScore += 1
            }
            return
        }

        if board.allSatisfy({ $0 != nil }) {
            isDraw = true
            return
        }

        currentPlayer = currentPlayer.next
    }

    private func hasWon(_ player: Player) -> Bool {
        winningLines.contains { line in
            line.allSatisfy { board[$0] == player }
        }
    }

    private func resetBoard() {
        withAnimation(.easeInOut(duration: 0.2)) {
            board = Array(repeating: nil, count: 9)
            currentPlayer = .x
            winner = nil
            isDraw = false
        }
    }

    private func resetScores() {
        resetBoard()
        xScore = 0
        oScore = 0
    }

    private func cellAccessibilityLabel(for index: Int) -> String {
        if let player = board[index] {
            return "Casilla \(index + 1), jugador \(player.rawValue)"
        }

        return "Casilla \(index + 1), vacía"
    }
}

private struct ScoreView: View {
    let title: String
    let score: Int
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)

            Text("\(score)")
                .font(.title.weight(.bold))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(AppTheme.tileBackground, in: RoundedRectangle(cornerRadius: 8))
    }
}

private enum AppTheme {
    static var background: Color {
#if os(iOS)
        Color(uiColor: .systemBackground)
#elseif os(macOS)
        Color(nsColor: .windowBackgroundColor)
#else
        Color(.white)
#endif
    }

    static var secondaryBackground: Color {
#if os(iOS)
        Color(uiColor: .secondarySystemBackground)
#elseif os(macOS)
        Color(nsColor: .underPageBackgroundColor)
#else
        Color(.gray.opacity(0.12))
#endif
    }

    static var tileBackground: Color {
#if os(iOS)
        Color(uiColor: .tertiarySystemBackground)
#elseif os(macOS)
        Color(nsColor: .controlBackgroundColor)
#else
        Color(.white)
#endif
    }
}

#Preview {
    ContentView()
}
