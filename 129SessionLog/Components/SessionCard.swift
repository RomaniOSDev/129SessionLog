//
//  SessionCard.swift
//  129SessionLog
//

import SwiftUI

struct SessionCard: View {
    let session: GameSession

    private var borderAccent: Color {
        session.isFavorite ? .sessionSuccess : .sessionActive
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.sessionActive.opacity(0.35), Color.sessionActive.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                        .shadow(color: Color.sessionActive.opacity(0.25), radius: 6, x: 0, y: 3)
                    Image(systemName: "gamecontroller.fill")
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
                    Text(session.gameName)
                        .foregroundColor(.white)
                        .font(.headline)

                    Text(formattedDateTime(session.startTime))
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text(session.formattedDuration)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.sessionSuccess, .sessionSuccess.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .font(.headline)

                    if let rating = session.rating {
                        HStack(spacing: 2) {
                            ForEach(1...5, id: \.self) { i in
                                Image(systemName: i <= rating ? "star.fill" : "star")
                                    .font(.caption2)
                                    .foregroundColor(.sessionSuccess)
                                    .shadow(color: Color.sessionSuccess.opacity(0.4), radius: 2, x: 0, y: 1)
                            }
                        }
                    }
                }
            }

            if !session.achievements.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(session.achievements, id: \.self) { achievement in
                            Text(achievement)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.sessionSuccess.opacity(0.35), Color.sessionSuccess.opacity(0.12)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                                .foregroundColor(.sessionSuccess)
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.sessionSuccess.opacity(0.45), lineWidth: 0.5)
                                )
                        }
                    }
                }
            }
        }
        .padding()
        .sessionDepthCard(
            cornerRadius: 16,
            accent: .sessionActive,
            borderAccent: borderAccent,
            elevation: .listRow
        )
    }
}
