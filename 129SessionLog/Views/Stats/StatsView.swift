//
//  StatsView.swift
//  129SessionLog
//

import Charts
import SwiftUI

struct StatsView: View {
    @ObservedObject var viewModel: SessionLogViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            StatCard(
                                title: "Total hours",
                                value: "\(viewModel.totalHours)",
                                icon: "clock.fill",
                                accent: .sessionActive
                            )

                            StatCard(
                                title: "Sessions",
                                value: "\(viewModel.totalSessions)",
                                icon: "gamecontroller.fill",
                                accent: .sessionActive
                            )

                            StatCard(
                                title: "Games",
                                value: "\(viewModel.games.count)",
                                icon: "square.stack.3d.up.fill",
                                accent: .sessionActive
                            )

                            StatCard(
                                title: "Day streak",
                                value: "\(viewModel.streakDays)",
                                icon: "flame.fill",
                                accent: .sessionSuccess
                            )
                        }
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Weekly activity")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color.sessionActive.opacity(0.9)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )

                            Chart {
                                ForEach(viewModel.weeklyActivity) { data in
                                    BarMark(
                                        x: .value("Day", data.day),
                                        y: .value("Hours", data.hours)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.sessionSuccess, .sessionSuccess.opacity(0.45)],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                }
                            }
                            .frame(height: 160)
                        }
                        .sessionPanel(cornerRadius: 18)
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Top games by time")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color.sessionActive.opacity(0.9)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )

                            ForEach(viewModel.topGames) { game in
                                HStack {
                                    Text(game.name)
                                        .foregroundColor(.white)

                                    Spacer()

                                    Text("\(game.hours) h")
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.sessionSuccess, .sessionSuccess.opacity(0.8)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .bold()
                                }
                                .padding(.vertical, 6)
                            }
                        }
                        .sessionPanel(cornerRadius: 18)
                        .padding(.horizontal)

                        VStack(alignment: .leading, spacing: 12) {
                            Text("Top genres")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.white, Color.sessionActive.opacity(0.9)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )

                            ForEach(viewModel.topGenres) { genre in
                                HStack {
                                    Image(systemName: genre.icon)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.sessionActive, .sessionActive.opacity(0.7)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(width: 30)
                                        .shadow(color: Color.sessionActive.opacity(0.35), radius: 4, x: 0, y: 2)

                                    Text(genre.name)
                                        .foregroundColor(.white)

                                    Spacer()

                                    Text("\(genre.hours) h")
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.sessionSuccess, .sessionSuccess.opacity(0.8)],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .bold()
                                }
                                .padding(.vertical, 6)
                            }
                        }
                        .sessionPanel(cornerRadius: 18)
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
