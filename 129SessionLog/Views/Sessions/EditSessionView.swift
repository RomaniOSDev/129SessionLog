//
//  EditSessionView.swift
//  129SessionLog
//

import SwiftUI

struct EditSessionView: View {
    let session: GameSession
    @ObservedObject var viewModel: SessionLogViewModel
    @Binding var isPresented: Bool

    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var achievementLines: [String] = [""]
    @State private var rating: Int?
    @State private var notes = ""
    @State private var isFavorite = false

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                Form {
                    Section(header: Text("Time range").foregroundColor(.gray)) {
                        DatePicker("Start", selection: $startTime, displayedComponents: [.date, .hourAndMinute])
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                        DatePicker(
                            "End",
                            selection: $endTime,
                            in: startTime...Date.distantFuture,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                    }

                    Section(header: Text("Achievements").foregroundColor(.gray)) {
                        ForEach(achievementLines.indices, id: \.self) { index in
                            HStack {
                                TextField("Achievement", text: $achievementLines[index])
                                    .foregroundColor(.white)
                                Button {
                                    achievementLines.remove(at: index)
                                } label: {
                                    Image(systemName: "minus.circle")
                                        .foregroundColor(.sessionSuccess)
                                }
                            }
                        }
                        Button("Add achievement line") {
                            achievementLines.append("")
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
                    }

                    Section(header: Text("Notes").foregroundColor(.gray)) {
                        TextEditor(text: $notes)
                            .frame(minHeight: 80)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                    }

                    Section {
                        Toggle("Favorite session", isOn: $isFavorite)
                            .tint(.sessionSuccess)
                    }
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
                .onChange(of: startTime) { newStart in
                    if endTime < newStart {
                        endTime = newStart.addingTimeInterval(60)
                    }
                }
            }
            .navigationTitle("Edit session")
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
                }
            }
            .onAppear {
                startTime = session.startTime
                if let end = session.endTime {
                    endTime = end
                } else {
                    endTime = session.startTime.addingTimeInterval(TimeInterval(max(session.duration, 1) * 60))
                }
                achievementLines = session.achievements.isEmpty ? [""] : session.achievements
                rating = session.rating
                notes = session.notes ?? ""
                isFavorite = session.isFavorite
            }
        }
    }

    private func save() {
        let names = achievementLines
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        let noteText = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let durationMinutes = max(0, Int(endTime.timeIntervalSince(startTime) / 60))

        var updated = session
        updated.startTime = startTime
        updated.endTime = endTime
        updated.duration = durationMinutes
        updated.achievements = names
        updated.rating = rating
        updated.notes = noteText.isEmpty ? nil : noteText
        updated.isFavorite = isFavorite

        viewModel.updateSession(updated)
        isPresented = false
    }
}
