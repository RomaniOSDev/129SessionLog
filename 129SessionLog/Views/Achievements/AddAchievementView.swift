//
//  AddAchievementView.swift
//  129SessionLog
//

import SwiftUI

struct AddAchievementView: View {
    @ObservedObject var viewModel: SessionLogViewModel
    @Binding var isPresented: Bool

    @State private var isAllGames = false
    @State private var selectedGameId: UUID?
    @State private var name = ""
    @State private var description = ""
    @State private var rarityChoice = ""
    @State private var tagsCommaSeparated = ""
    @State private var isUnlocked = false

    private let rarities = ["Rare", "Epic", "Legendary"]

    private var canSave: Bool {
        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !n.isEmpty else { return false }
        if isAllGames { return true }
        if viewModel.games.isEmpty { return false }
        guard let id = selectedGameId,
              viewModel.games.contains(where: { $0.id == id }) else { return false }
        return true
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                Form {
                    Section {
                        Toggle("All games (general)", isOn: $isAllGames)
                            .tint(.sessionSuccess)

                        if !isAllGames {
                            if viewModel.games.isEmpty {
                                Text("Add a game first, or use “All games”.")
                                    .foregroundColor(.gray)
                                    .font(.subheadline)
                            } else {
                                Picker("Game", selection: $selectedGameId) {
                                    Text("Select game").tag(Optional<UUID>.none)
                                    ForEach(viewModel.games) { game in
                                        Text(game.name).tag(Optional(game.id))
                                    }
                                }
                                .accentColor(.sessionActive)
                            }
                        }
                    }

                    Section {
                        TextField("Name", text: $name)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)

                        TextField("Description", text: $description, axis: .vertical)
                            .lineLimit(2...4)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)

                        TextField("Tags (comma-separated)", text: $tagsCommaSeparated)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)

                        Picker("Rarity", selection: $rarityChoice) {
                            Text("None").tag("")
                            ForEach(rarities, id: \.self) { r in
                                Text(r).tag(r)
                            }
                        }
                        .accentColor(.sessionActive)

                        Toggle("Unlocked", isOn: $isUnlocked)
                            .tint(.sessionSuccess)
                    }
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
                .onAppear {
                    if viewModel.games.isEmpty {
                        isAllGames = true
                    } else if selectedGameId == nil {
                        selectedGameId = viewModel.games.first?.id
                    }
                }
                .onChange(of: isAllGames) { all in
                    if all {
                        selectedGameId = nil
                    } else if selectedGameId == nil, let first = viewModel.games.first {
                        selectedGameId = first.id
                    }
                }
            }
            .navigationTitle("Add achievement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        isPresented = false
                    }
                    .foregroundColor(.sessionActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .foregroundColor(.sessionSuccess)
                    .disabled(!canSave)
                }
            }
        }
    }

    private func parsedTags() -> [String] {
        tagsCommaSeparated
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func save() {
        let tags = parsedTags()
        let achievement: Achievement
        if isAllGames {
            achievement = Achievement(
                id: UUID(),
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                description: description.trimmingCharacters(in: .whitespacesAndNewlines),
                gameId: nil,
                gameName: Achievement.generalGameName,
                dateUnlocked: isUnlocked ? Date() : nil,
                isUnlocked: isUnlocked,
                rarity: rarityChoice.isEmpty ? nil : rarityChoice,
                tags: tags
            )
        } else {
            guard let id = selectedGameId,
                  let game = viewModel.games.first(where: { $0.id == id }) else { return }
            achievement = Achievement(
                id: UUID(),
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                description: description.trimmingCharacters(in: .whitespacesAndNewlines),
                gameId: game.id,
                gameName: game.name,
                dateUnlocked: isUnlocked ? Date() : nil,
                isUnlocked: isUnlocked,
                rarity: rarityChoice.isEmpty ? nil : rarityChoice,
                tags: tags
            )
        }
        viewModel.addAchievement(achievement)
        isPresented = false
    }
}
