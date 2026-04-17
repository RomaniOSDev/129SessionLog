//
//  EndSessionView.swift
//  129SessionLog
//

import SwiftUI

struct EndSessionView: View {
    @ObservedObject var viewModel: SessionLogViewModel
    @Binding var isPresented: Bool

    @State private var achievements: [String] = [""]
    @State private var rating: Int?
    @State private var notes = ""
    @State private var isFavorite = false

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                VStack(spacing: 0) {
                    Form {
                        Section(header: Text("Achievements").foregroundColor(.gray)) {
                            ForEach(achievements.indices, id: \.self) { index in
                                HStack {
                                    TextField("Achievement", text: $achievements[index])
                                        .foregroundColor(.white)

                                    Button {
                                        achievements.remove(at: index)
                                    } label: {
                                        Image(systemName: "minus.circle")
                                            .foregroundColor(.sessionSuccess)
                                    }
                                }
                            }

                            Button("Add achievement") {
                                achievements.append("")
                            }
                            .foregroundColor(.sessionActive)
                        }

                        Section(header: Text("Rating").foregroundColor(.gray)) {
                            Picker("Rating", selection: $rating) {
                                Text("—").tag(Optional<Int>.none)
                                ForEach(1...5, id: \.self) { i in
                                    Text(String(repeating: "★", count: i)).tag(Optional(i))
                                }
                            }
                            .pickerStyle(.segmented)

                            TextEditor(text: $notes)
                                .frame(height: 80)
                                .foregroundColor(.white)
                                .accentColor(.sessionActive)
                        }

                        Section {
                            Toggle("Add to favorites", isOn: $isFavorite)
                                .tint(.sessionSuccess)
                        }
                    }
                    .scrollContentBackground(.hidden)
                    .foregroundColor(.white)

                    HStack(spacing: 16) {
                        Button("Cancel") {
                            isPresented = false
                        }
                        .foregroundColor(.sessionSuccess)

                        Button("End session") {
                            let names = achievements.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
                            let noteText = notes.trimmingCharacters(in: .whitespacesAndNewlines)
                            viewModel.endSession(
                                achievements: names,
                                rating: rating,
                                notes: noteText.isEmpty ? nil : noteText,
                                isFavorite: isFavorite
                            )
                            isPresented = false
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color.sessionSuccess, Color.sessionSuccess.opacity(0.75)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .foregroundColor(Color.sessionBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                        )
                        .sessionButtonGlow(accent: .sessionSuccess)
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
            .navigationTitle("End session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .onAppear {
                if let n = viewModel.activeSession?.notes {
                    notes = n
                }
            }
        }
    }
}
