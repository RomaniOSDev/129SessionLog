//
//  AchievementsView.swift
//  129SessionLog
//

import SwiftUI

struct AchievementsView: View {
    @ObservedObject var viewModel: SessionLogViewModel
    @State private var showAddAchievementSheet = false
    @State private var selectedAchievement: Achievement?

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                VStack(spacing: 12) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(
                                title: "All",
                                isSelected: viewModel.selectedFilter == nil,
                                color: .sessionActive
                            )
                            .onTapGesture { viewModel.selectedFilter = nil }

                            FilterChip(
                                title: "Unlocked",
                                isSelected: viewModel.selectedFilter == .unlocked,
                                color: .sessionSuccess
                            )
                            .onTapGesture { viewModel.selectedFilter = .unlocked }

                            FilterChip(
                                title: "Locked",
                                isSelected: viewModel.selectedFilter == .locked,
                                color: .sessionActive
                            )
                            .onTapGesture { viewModel.selectedFilter = .locked }
                        }
                    }
                    .padding(.horizontal)

                    if !viewModel.allAchievementTags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                FilterChip(
                                    title: "All tags",
                                    isSelected: viewModel.selectedAchievementTag == nil,
                                    color: .sessionActive
                                )
                                .onTapGesture { viewModel.selectedAchievementTag = nil }

                                ForEach(viewModel.allAchievementTags, id: \.self) { tag in
                                    FilterChip(
                                        title: tag,
                                        isSelected: viewModel.selectedAchievementTag == tag,
                                        color: .sessionSuccess
                                    )
                                    .onTapGesture {
                                        viewModel.selectedAchievementTag = tag
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    List {
                        Section {
                            ForEach(viewModel.achievementsForList) { achievement in
                                AchievementCard(achievement: achievement)
                                    .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 12, trailing: 16))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        selectedAchievement = achievement
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button(role: .destructive) {
                                            viewModel.deleteAchievement(achievement)
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }

                                        Button {
                                            viewModel.toggleAchievement(achievement)
                                        } label: {
                                            Label(
                                                achievement.isUnlocked ? "Lock" : "Unlock",
                                                systemImage: "checkmark"
                                            )
                                        }
                                        .tint(.sessionSuccess)
                                    }
                            }

                            Button {
                                showAddAchievementSheet = true
                            } label: {
                                Text("Add achievement")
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
                        if viewModel.achievementsForList.isEmpty && !viewModel.achievements.isEmpty {
                            Text("No matches")
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.large)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .searchable(text: $viewModel.achievementSearchQuery, prompt: "Search achievements")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        ForEach(SessionLogViewModel.AchievementSort.allCases, id: \.self) { option in
                            Button {
                                viewModel.achievementSort = option
                            } label: {
                                HStack {
                                    Text(option.title)
                                    if viewModel.achievementSort == option {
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
        .sheet(isPresented: $showAddAchievementSheet) {
            AddAchievementView(viewModel: viewModel, isPresented: $showAddAchievementSheet)
        }
        .sheet(item: $selectedAchievement) { achievement in
            AchievementEditorSheet(achievement: achievement, viewModel: viewModel)
        }
    }
}

private struct AchievementEditorSheet: View {
    @State private var draft: Achievement
    @State private var tagLines: [String]
    @State private var rarityChoice: String

    @ObservedObject var viewModel: SessionLogViewModel
    @Environment(\.dismiss) private var dismiss

    private let rarities = ["Rare", "Epic", "Legendary"]

    init(achievement: Achievement, viewModel: SessionLogViewModel) {
        self.viewModel = viewModel
        _draft = State(initialValue: achievement)
        _tagLines = State(initialValue: achievement.tags.isEmpty ? [""] : achievement.tags)
        _rarityChoice = State(initialValue: achievement.rarity ?? "")
    }

    var body: some View {
        NavigationStack {
            ZStack {
                SessionScreenBackground()

                Form {
                    Section(header: Text("Game").foregroundColor(.gray)) {
                        Text(draft.gameId == nil ? Achievement.generalGameName : draft.gameName)
                            .foregroundColor(.white)
                    }

                    Section {
                        TextField("Name", text: $draft.name)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)

                        TextField("Description", text: $draft.description, axis: .vertical)
                            .lineLimit(2...6)
                            .foregroundColor(.white)
                            .accentColor(.sessionActive)
                    }

                    Section(header: Text("Tags").foregroundColor(.gray)) {
                        ForEach(tagLines.indices, id: \.self) { index in
                            HStack {
                                TextField("Tag", text: $tagLines[index])
                                    .foregroundColor(.white)
                                Button {
                                    tagLines.remove(at: index)
                                } label: {
                                    Image(systemName: "minus.circle")
                                        .foregroundColor(.sessionSuccess)
                                }
                            }
                        }
                        Button("Add tag") {
                            tagLines.append("")
                        }
                        .foregroundColor(.sessionActive)
                    }

                    Section(header: Text("Rarity").foregroundColor(.gray)) {
                        Picker("Rarity", selection: $rarityChoice) {
                            Text("None").tag("")
                            ForEach(rarities, id: \.self) { r in
                                Text(r).tag(r)
                            }
                        }
                        .accentColor(.sessionActive)
                    }

                    Section {
                        Toggle("Unlocked", isOn: $draft.isUnlocked)
                            .tint(.sessionSuccess)
                    }
                }
                .scrollContentBackground(.hidden)
                .foregroundColor(.white)
            }
            .navigationTitle("Edit achievement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.sessionBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.sessionActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .foregroundColor(.sessionSuccess)
                }
                ToolbarItem(placement: .destructiveAction) {
                    Button("Delete") {
                        viewModel.deleteAchievement(draft)
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
        }
    }

    private func save() {
        let tags = tagLines
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        draft.tags = tags
        draft.rarity = rarityChoice.isEmpty ? nil : rarityChoice
        if draft.isUnlocked {
            if draft.dateUnlocked == nil {
                draft.dateUnlocked = Date()
            }
        } else {
            draft.dateUnlocked = nil
        }
        viewModel.updateAchievement(draft)
        dismiss()
    }
}
