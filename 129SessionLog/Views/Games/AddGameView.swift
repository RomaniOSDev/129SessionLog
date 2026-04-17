//
//  AddGameView.swift
//  129SessionLog
//

import SwiftUI

struct AddGameView: View {
    @ObservedObject var viewModel: SessionLogViewModel
    @Binding var isPresented: Bool

    @State private var name = ""
    @State private var genre: GameGenre = .other
    @State private var platform: GamePlatform = .pc
    @State private var developer = ""
    @State private var publisher = ""
    @State private var releaseYear = ""
    @State private var notes = ""
    @State private var isFavorite = false

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                Form {
                    Section {
                        TextField("Title", text: $name)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)

                        Picker("Genre", selection: $genre) {
                            ForEach(GameGenre.allCases, id: \.self) { g in
                                Text(g.rawValue).tag(g)
                            }
                        }
                        .accentColor(.sessionActive)

                        Picker("Platform", selection: $platform) {
                            ForEach(GamePlatform.allCases, id: \.self) { p in
                                Text(p.rawValue).tag(p)
                            }
                        }
                        .accentColor(.sessionActive)

                        Toggle("Favorite", isOn: $isFavorite)
                            .tint(.sessionSuccess)
                    }

                    Section(header: Text("Details").foregroundColor(.gray)) {
                        TextField("Developer (optional)", text: $developer)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                        TextField("Publisher (optional)", text: $publisher)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                        TextField("Release year (optional)", text: $releaseYear)
                            .keyboardType(.numberPad)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                    }

                    Section(header: Text("Notes").foregroundColor(.gray)) {
                        TextEditor(text: $notes)
                            .frame(minHeight: 80)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                    }
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("Add game")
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

    private func save() {
        let year = Int(releaseYear.trimmingCharacters(in: .whitespacesAndNewlines))
        let dev = developer.trimmingCharacters(in: .whitespacesAndNewlines)
        let pub = publisher.trimmingCharacters(in: .whitespacesAndNewlines)
        let note = notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let game = Game(
            id: UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            genre: genre,
            platform: platform,
            developer: dev.isEmpty ? nil : dev,
            publisher: pub.isEmpty ? nil : pub,
            releaseYear: year,
            coverImage: nil,
            notes: note.isEmpty ? nil : note,
            isFavorite: isFavorite,
            createdAt: Date()
        )
        viewModel.addGame(game)
        isPresented = false
    }
}
