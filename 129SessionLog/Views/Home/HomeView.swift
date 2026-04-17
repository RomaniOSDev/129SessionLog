//
//  HomeView.swift
//  129SessionLog
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: SessionLogViewModel
    @State private var showStartSessionSheet = false
    @State private var showEndSessionSheet = false
    @State private var selectedSession: GameSession?

    private let statColumns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        headerBlock
                        sessionHeroCard
                        statsSection
                        if !viewModel.quickStartGames.isEmpty {
                            quickStartSection
                        }
                        recentSessionsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 28)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .sheet(isPresented: $showStartSessionSheet) {
            StartSessionView(viewModel: viewModel, isPresented: $showStartSessionSheet)
        }
        .sheet(isPresented: $showEndSessionSheet) {
            EndSessionView(viewModel: viewModel, isPresented: $showEndSessionSheet)
        }
        .sheet(item: $selectedSession) { session in
            SessionDetailSheet(session: session, viewModel: viewModel)
        }
    }

    private var headerBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(greeting)
                .font(.title.bold())
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Color.sessionActive.opacity(0.95)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            Text(dateSubtitle)
                .font(.subheadline)
                .foregroundColor(.gray.opacity(0.9))
            Text("Your play snapshot — tap a session for details.")
                .font(.caption)
                .foregroundColor(.gray.opacity(0.75))
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    @ViewBuilder
    private var sessionHeroCard: some View {
        if let active = viewModel.activeSession {
            TimelineView(.periodic(from: .now, by: 1)) { _ in
                activeSessionCard(active)
            }
        } else {
            idleHeroCard
        }
    }

    private func activeSessionCard(_ active: GameSession) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color.sessionSuccess.opacity(0.45), Color.sessionSuccess.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 52, height: 52)
                        .shadow(color: Color.sessionSuccess.opacity(0.45), radius: 10, x: 0, y: 4)
                    Image(systemName: "play.fill")
                        .font(.title3)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.sessionSuccess, .sessionSuccess.opacity(0.75)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Live session")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.sessionSuccess)
                    Text(active.gameName)
                        .font(.title3.bold())
                        .foregroundColor(.white)
                        .lineLimit(2)
                }

                Spacer(minLength: 0)

                VStack(alignment: .trailing, spacing: 2) {
                    Text(active.formattedDuration)
                        .font(.system(.title2, design: .rounded).bold())
                        .foregroundColor(.sessionSuccess)
                        .monospacedDigit()
                    Text("elapsed")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }

            Button {
                showEndSessionSheet = true
            } label: {
                Label("End session", systemImage: "stop.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color.sessionSuccess, Color.sessionSuccess.opacity(0.78)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(Color.sessionBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.25), lineWidth: 1)
                    )
                    .sessionButtonGlow(accent: .sessionSuccess)
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .sessionDepthCard(
            cornerRadius: 20,
            accent: .sessionSuccess,
            borderAccent: .sessionActive,
            elevation: .floating
        )
    }

    private var idleHeroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "gamecontroller.fill")
                    .font(.title2)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.sessionActive, .sessionActive.opacity(0.75)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 48, height: 48)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.sessionActive.opacity(0.4), Color.sessionActive.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .shadow(color: Color.sessionActive.opacity(0.35), radius: 8, x: 0, y: 4)

                VStack(alignment: .leading, spacing: 4) {
                    Text("No active session")
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("Start tracking your next play block.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }

            Button {
                showStartSessionSheet = true
            } label: {
                Label("Start session", systemImage: "play.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [Color.sessionActive, Color.sessionActive.opacity(0.68)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                    )
                    .sessionButtonGlow(accent: .sessionActive)
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .sessionDepthCard(cornerRadius: 20, accent: .sessionActive, elevation: .floating)
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("At a glance")
                .font(.headline)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, Color.sessionActive.opacity(0.92)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            LazyVGrid(columns: statColumns, spacing: 12) {
                HomeStatTile(
                    title: "Total hours",
                    value: "\(viewModel.totalHours)",
                    icon: "clock.fill",
                    accent: .sessionActive
                )
                HomeStatTile(
                    title: "Sessions",
                    value: "\(viewModel.totalSessions)",
                    icon: "gamecontroller.fill",
                    accent: .sessionActive
                )
                HomeStatTile(
                    title: "Avg. length",
                    value: "\(viewModel.averageSession)m",
                    icon: "chart.bar.fill",
                    accent: .sessionSuccess
                )
                HomeStatTile(
                    title: "Unlocked",
                    value: "\(viewModel.achievementsUnlocked)",
                    icon: "star.fill",
                    accent: .sessionSuccess
                )
            }

            HStack(spacing: 10) {
                if viewModel.streakDays > 0 {
                    HomeInsightChip(
                        icon: "flame.fill",
                        text: "\(viewModel.streakDays)-day streak",
                        color: .sessionSuccess
                    )
                }
                HomeInsightChip(
                    icon: "square.stack.fill",
                    text: "\(viewModel.games.count) games",
                    color: .sessionActive
                )
                Spacer(minLength: 0)
            }
        }
    }

    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Quick start")
                    .font(.headline)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.sessionActive.opacity(0.9)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Spacer()
                Button {
                    showStartSessionSheet = true
                } label: {
                    Text("More")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.sessionActive)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(viewModel.quickStartGames) { game in
                        Button {
                            viewModel.startSession(gameId: game.id, gameName: game.name, notes: nil)
                        } label: {
                            Text(game.name)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .foregroundColor(.white)
                                .background(
                                    LinearGradient(
                                        colors: [Color.sessionActive.opacity(0.95), Color.sessionActive.opacity(0.55)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(Capsule(style: .continuous))
                                .overlay(
                                    Capsule(style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                                )
                                .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)
                                .shadow(color: Color.sessionActive.opacity(0.35), radius: 12, x: 0, y: 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.vertical, 2)
            }
        }
    }

    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Recent sessions")
                    .font(.headline)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.sessionActive.opacity(0.9)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Spacer()
                if viewModel.totalSessions > viewModel.recentSessions.count {
                    Text("Last \(viewModel.recentSessions.count)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            if viewModel.recentSessions.isEmpty {
                Text("No sessions yet — start your first one above.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 28)
                    .sessionDepthCard(cornerRadius: 18, accent: .sessionActive, elevation: .floating)
            } else {
                VStack(spacing: 12) {
                    ForEach(viewModel.recentSessions) { session in
                        SessionCard(session: session)
                            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .onTapGesture {
                                selectedSession = session
                            }
                            .contextMenu {
                                Button {
                                    viewModel.toggleFavoriteSession(session)
                                } label: {
                                    Label("Toggle favorite", systemImage: "star")
                                }
                                Button(role: .destructive) {
                                    viewModel.deleteSession(session)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Good night"
        }
    }

    private var dateSubtitle: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: Date())
    }
}

// MARK: - Home stat tile

private struct HomeInsightChip: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            Text(text)
                .font(.caption.weight(.medium))
        }
        .foregroundStyle(
            LinearGradient(
                colors: [color, color.opacity(0.85)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(
            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0.22), Color.sessionBackground.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [color.opacity(0.55), color.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 3)
        .shadow(color: color.opacity(0.2), radius: 10, x: 0, y: 4)
    }
}

private struct HomeStatTile: View {
    let title: String
    let value: String
    let icon: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundColor(accent)
                    .frame(width: 36, height: 36)
                    .background(accent.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                Spacer(minLength: 0)
            }
            Text(value)
                .font(.system(.title2, design: .rounded).bold())
                .foregroundColor(.white)
                .minimumScaleFactor(0.8)
                .lineLimit(1)
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .sessionDepthCard(cornerRadius: 16, accent: accent, borderAccent: accent, elevation: .floating)
    }
}

#Preview {
    HomeView(viewModel: SessionLogViewModel())
        .preferredColorScheme(.dark)
}
