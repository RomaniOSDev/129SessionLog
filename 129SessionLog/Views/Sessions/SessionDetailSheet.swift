//
//  SessionDetailSheet.swift
//  129SessionLog
//

import SwiftUI

struct SessionDetailSheet: View {
    let session: GameSession
    @ObservedObject var viewModel: SessionLogViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showEdit = false

    private var live: GameSession {
        viewModel.sessions.first(where: { $0.id == session.id }) ?? session
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        SessionCard(session: live)
                        if let notes = live.notes, !notes.isEmpty {
                            Text("Notes")
                                .font(.headline)
                                .foregroundColor(.sessionSuccess)
                            Text(notes)
                                .foregroundColor(.white)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(live.gameName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(.sessionActive)
                }
                ToolbarItem(placement: .primaryAction) {
                    if !live.isActive {
                        Button("Edit") {
                            showEdit = true
                        }
                        .foregroundColor(.sessionActive)
                    }
                }
            }
            .sheet(isPresented: $showEdit) {
                EditSessionView(session: live, viewModel: viewModel, isPresented: $showEdit)
            }
        }
    }
}
