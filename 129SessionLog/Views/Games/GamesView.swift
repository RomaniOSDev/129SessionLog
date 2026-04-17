//
//  GamesView.swift
//  129SessionLog
//

import SwiftUI

struct GamesView: View {
    @ObservedObject var viewModel: SessionLogViewModel
    @State private var showAddGameSheet = false
    @State private var selectedGame: Game?

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                List {
                    Section {
                        ForEach(viewModel.gamesForList) { game in
                            GameCard(
                                game: game,
                                hours: viewModel.gameHours(for: game.id),
                                sessionsCount: viewModel.gameSessionsCount(for: game.id)
                            )
                            .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 12, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedGame = game
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    viewModel.deleteGame(game)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }

                                Button {
                                    viewModel.toggleFavoriteGame(game)
                                } label: {
                                    Label("Favorite", systemImage: "star")
                                }
                                .tint(.sessionSuccess)
                            }
                        }

                        Button {
                            showAddGameSheet = true
                        } label: {
                            Text("Add game")
                                .font(.headline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .foregroundColor(.white)
                                .background(
                                    LinearGradient(
                                        colors: [Color.sessionActive, Color.sessionActive.opacity(0.72)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                                )
                                .sessionButtonGlow(accent: .sessionActive)
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .overlay {
                    if viewModel.gamesForList.isEmpty && !viewModel.games.isEmpty {
                        Text("No matches")
                            .foregroundColor(.gray)
                    }
                }
            }
            .navigationTitle("My games")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .searchable(text: $viewModel.gameSearchQuery, prompt: "Search games")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        ForEach(SessionLogViewModel.GameSort.allCases, id: \.self) { option in
                            Button {
                                viewModel.gameSort = option
                            } label: {
                                HStack {
                                    Text(option.title)
                                    if viewModel.gameSort == option {
                                        Image(systemName: "checkmark")
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle")
                            .foregroundColor(.sessionSuccess)
                    }
                }
            }
        }
        .sheet(isPresented: $showAddGameSheet) {
            AddGameView(viewModel: viewModel, isPresented: $showAddGameSheet)
        }
        .sheet(item: $selectedGame) { game in
            GameDetailSheet(game: game, viewModel: viewModel)
        }
    }
}

private struct GameDetailSheet: View {
    let game: Game
    @ObservedObject var viewModel: SessionLogViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        GameCard(
                            game: game,
                            hours: viewModel.gameHours(for: game.id),
                            sessionsCount: viewModel.gameSessionsCount(for: game.id)
                        )

                        if let dev = game.developer, !dev.isEmpty {
                            labeled("Developer", value: dev)
                        }
                        if let pub = game.publisher, !pub.isEmpty {
                            labeled("Publisher", value: pub)
                        }
                        if let y = game.releaseYear {
                            labeled("Release year", value: "\(y)")
                        }
                        if let notes = game.notes, !notes.isEmpty {
                            labeled("Notes", value: notes)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(game.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.sessionActive)
                }
            }
        }
    }

    private func labeled(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gray, Color.sessionActive.opacity(0.85)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            Text(value)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .sessionDepthCard(cornerRadius: 14, accent: .sessionActive, elevation: .subtle)
    }
}
