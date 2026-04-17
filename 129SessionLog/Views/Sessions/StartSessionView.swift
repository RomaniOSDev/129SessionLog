//
//  StartSessionView.swift
//  129SessionLog
//

import SwiftUI

struct StartSessionView: View {
    @ObservedObject var viewModel: SessionLogViewModel
    @Binding var isPresented: Bool

    @State private var selectedGameId: UUID?
    @State private var newGameName = ""
    @State private var newGameGenre: GameGenre = .other
    @State private var newGamePlatform: GamePlatform = .pc
    @State private var notes = ""

    private var canStart: Bool {
        if let id = selectedGameId {
            return viewModel.games.contains { $0.id == id }
        }
        return !newGameName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                VStack(spacing: 0) {
                    Form {
                        if !viewModel.quickStartGames.isEmpty {
                            Section(header: Text("Quick start").foregroundColor(.gray)) {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(viewModel.quickStartGames) { game in
                                            Button {
                                                viewModel.startSession(gameId: game.id, gameName: game.name, notes: nil)
                                                isPresented = false
                                            } label: {
                                                Text(game.name)
                                                    .font(.subheadline.weight(.medium))
                                                    .lineLimit(1)
                                                    .padding(.horizontal, 14)
                                                    .padding(.vertical, 10)
                                                    .foregroundColor(.white)
                                                    .background(
                                                        LinearGradient(
                                                            colors: [Color.sessionActive.opacity(0.95), Color.sessionActive.opacity(0.5)],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        )
                                                    )
                                                    .clipShape(Capsule(style: .continuous))
                                                    .overlay(
                                                        Capsule(style: .continuous)
                                                            .strokeBorder(Color.white.opacity(0.2), lineWidth: 1)
                                                    )
                                                    .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 3)
                                                    .shadow(color: Color.sessionActive.opacity(0.3), radius: 8, x: 0, y: 3)
                                            }
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                                .listRowBackground(Color.clear)
                            }
                        }

                        Section {
                            Picker("Game", selection: $selectedGameId) {
                                ForEach(viewModel.games) { game in
                                    Text(game.name).tag(Optional(game.id))
                                }
                                Text("New game").tag(Optional<UUID>.none)
                            }
                            .accentColor(.sessionActive)

                            if selectedGameId == nil {
                                TextField("Game title", text: $newGameName)
                                    .foregroundColor(.white)
                                    .accentColor(.sessionActive)

                                Picker("Genre", selection: $newGameGenre) {
                                    ForEach(GameGenre.allCases, id: \.self) { genre in
                                        Text(genre.rawValue).tag(genre)
                                    }
                                }
                                .accentColor(.sessionActive)

                                Picker("Platform", selection: $newGamePlatform) {
                                    ForEach(GamePlatform.allCases, id: \.self) { platform in
                                        Text(platform.rawValue).tag(platform)
                                    }
                                }
                                .accentColor(.sessionActive)
                            }
                        }

                        Section(header: Text("Notes").foregroundColor(.gray)) {
                            TextEditor(text: $notes)
                                .frame(height: 80)
                                .foregroundColor(.white)
                                .accentColor(.sessionActive)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .foregroundColor(.white)

                    HStack(spacing: 16) {
                        Button("Cancel") {
                            isPresented = false
                        }
                        .foregroundColor(.sessionActive)

                        Button("Start") {
                            startSession()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color.sessionActive, Color.sessionActive.opacity(0.72)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                        )
                        .sessionButtonGlow(accent: .sessionActive)
                        .disabled(!canStart)
                        .opacity(canStart ? 1 : 0.45)
                    }
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.sessionBackground.opacity(0.55), Color.sessionBackground],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: Color.black.opacity(0.45), radius: 16, x: 0, y: -6)
                }
            }
            .navigationTitle("New session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func startSession() {
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let noteValue = trimmedNotes.isEmpty ? nil : trimmedNotes

        if let id = selectedGameId, let game = viewModel.games.first(where: { $0.id == id }) {
            viewModel.startSession(gameId: game.id, gameName: game.name, notes: noteValue)
        } else {
            let name = newGameName.trimmingCharacters(in: .whitespacesAndNewlines)
            let game = Game(
                id: UUID(),
                name: name,
                genre: newGameGenre,
                platform: newGamePlatform,
                developer: nil,
                publisher: nil,
                releaseYear: nil,
                coverImage: nil,
                notes: nil,
                isFavorite: false,
                createdAt: Date()
            )
            viewModel.addGame(game)
            viewModel.startSession(gameId: game.id, gameName: game.name, notes: noteValue)
        }

        isPresented = false
    }
}
