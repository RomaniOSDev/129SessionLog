//
//  GameCard.swift
//  129SessionLog
//

import SwiftUI

struct GameCard: View {
    let game: Game
    let hours: Int
    let sessionsCount: Int

    var body: some View {
        HStack {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.sessionActive.opacity(0.4), Color.sessionActive.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 48, height: 48)
                    .shadow(color: Color.sessionActive.opacity(0.3), radius: 8, x: 0, y: 4)
                Image(systemName: game.platform.icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.sessionActive, .sessionActive.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .font(.title2)
            }

            VStack(alignment: .leading) {
                HStack {
                    Text(game.name)
                        .foregroundColor(.white)
                        .font(.headline)

                    if game.isFavorite {
                        Image(systemName: "star.fill")
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.sessionSuccess, .sessionSuccess.opacity(0.75)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .font(.caption)
                            .shadow(color: Color.sessionSuccess.opacity(0.45), radius: 4, x: 0, y: 2)
                    }
                }

                Text("\(game.genre.rawValue) • \(game.platform.rawValue)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            VStack(alignment: .trailing) {
                Text("\(hours) h")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.sessionSuccess, .sessionSuccess.opacity(0.85)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .font(.title3)
                    .bold()

                Text("\(sessionsCount) sessions")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .sessionDepthCard(
            cornerRadius: 16,
            accent: .sessionActive,
            borderAccent: game.isFavorite ? .sessionSuccess : .sessionActive,
            elevation: .listRow
        )
    }
}
