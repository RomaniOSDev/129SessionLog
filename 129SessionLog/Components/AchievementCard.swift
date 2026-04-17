//
//  AchievementCard.swift
//  129SessionLog
//

import SwiftUI

struct AchievementCard: View {
    let achievement: Achievement

    private var accent: Color {
        achievement.isUnlocked ? .sessionSuccess : .sessionActive
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.4), accent.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                        .shadow(color: accent.opacity(0.3), radius: 6, x: 0, y: 3)
                    Image(systemName: achievement.isUnlocked ? "star.fill" : "star")
                        .foregroundStyle(
                            LinearGradient(
                                colors: [accent, accent.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .font(.title2)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(achievement.name)
                        .foregroundColor(achievement.isUnlocked ? .white : .gray)
                        .font(.headline)

                    Text(achievement.gameId == nil ? Achievement.generalGameName : achievement.gameName)
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text(achievement.description)
                        .font(.caption2)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    if achievement.isUnlocked, let date = achievement.dateUnlocked {
                        Text(formattedShortDate(date))
                            .font(.caption2)
                            .foregroundColor(.sessionSuccess)
                    }

                    if let rarity = achievement.rarity {
                        Text(rarity)
                            .font(.caption2)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                (achievement.isUnlocked ? Color.sessionSuccess : Color.sessionActive).opacity(0.35),
                                                (achievement.isUnlocked ? Color.sessionSuccess : Color.sessionActive).opacity(0.12)
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .foregroundColor(achievement.isUnlocked ? .sessionSuccess : .sessionActive)
                            .overlay(
                                Capsule()
                                    .strokeBorder(
                                        (achievement.isUnlocked ? Color.sessionSuccess : Color.sessionActive).opacity(0.45),
                                        lineWidth: 0.5
                                    )
                            )
                    }
                }
            }

            if !achievement.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(achievement.tags.enumerated()), id: \.offset) { _, tag in
                            Text(tag)
                                .font(.caption2)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.sessionActive.opacity(0.22))
                                )
                                .foregroundColor(.sessionActive)
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.sessionActive.opacity(0.4), lineWidth: 0.5)
                                )
                        }
                    }
                }
            }
        }
        .padding()
        .sessionDepthCard(
            cornerRadius: 16,
            accent: accent,
            borderAccent: accent,
            elevation: .listRow
        )
    }
}
