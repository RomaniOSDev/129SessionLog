//
//  SessionLogViewModel.swift
//  129SessionLog
//

import Foundation
import Combine

final class SessionLogViewModel: ObservableObject {
    @Published var games: [Game] = []
    @Published var sessions: [GameSession] = []
    @Published var achievements: [Achievement] = []
    @Published var goals: [GameGoal] = []

    @Published var activeSession: GameSession?
    @Published var selectedFilter: AchievementFilter?

    @Published var gameSearchQuery = ""
    @Published var gameSort: GameSort = .nameAscending

    @Published var achievementSearchQuery = ""
    @Published var achievementSort: AchievementSort = .unlockedFirst
    /// `nil` = no tag filter; otherwise achievements must include this tag (case-insensitive).
    @Published var selectedAchievementTag: String?

    enum AchievementFilter {
        case unlocked, locked
    }

    enum GameSort: String, CaseIterable {
        case nameAscending
        case nameDescending
        case playtimeHigh
        case playtimeLow
        case sessionsHigh
        case favoriteFirst
        case createdNewest

        var title: String {
            switch self {
            case .nameAscending: return "Name A–Z"
            case .nameDescending: return "Name Z–A"
            case .playtimeHigh: return "Most played"
            case .playtimeLow: return "Least played"
            case .sessionsHigh: return "Most sessions"
            case .favoriteFirst: return "Favorites first"
            case .createdNewest: return "Recently added"
            }
        }
    }

    enum AchievementSort: String, CaseIterable {
        case nameAscending
        case nameDescending
        case gameName
        case unlockedFirst
        case lockedFirst
        case dateUnlockedNewest
        case dateUnlockedOldest

        var title: String {
            switch self {
            case .nameAscending: return "Name A–Z"
            case .nameDescending: return "Name Z–A"
            case .gameName: return "By game"
            case .unlockedFirst: return "Unlocked first"
            case .lockedFirst: return "Locked first"
            case .dateUnlockedNewest: return "Unlock date (newest)"
            case .dateUnlockedOldest: return "Unlock date (oldest)"
            }
        }
    }

    var totalHours: Int {
        sessions.reduce(0) { $0 + $1.duration } / 60
    }

    var totalSessions: Int {
        sessions.count
    }

    var averageSession: Int {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0) { $0 + $1.duration } / sessions.count
    }

    var achievementsUnlocked: Int {
        achievements.filter(\.isUnlocked).count
    }

    var streakDays: Int {
        let calendar = Calendar.current
        var streak = 0
        var date = calendar.startOfDay(for: Date())

        while true {
            let hasSession = sessions.contains { calendar.isDate($0.startTime, inSameDayAs: date) }
            if hasSession {
                streak += 1
                guard let prev = calendar.date(byAdding: .day, value: -1, to: date) else { break }
                date = prev
            } else {
                break
            }
        }

        return streak
    }

    var recentSessions: [GameSession] {
        Array(sessions.sorted { $0.startTime > $1.startTime }.prefix(10))
    }

    /// Up to 5 games from most recent completed sessions (unique), for quick start.
    var quickStartGames: [Game] {
        var seen = Set<UUID>()
        var result: [Game] = []
        for session in sessions.sorted(by: { $0.startTime > $1.startTime }) {
            if seen.insert(session.gameId).inserted {
                if let game = games.first(where: { $0.id == session.gameId }) {
                    result.append(game)
                    if result.count >= 5 { break }
                }
            }
        }
        return result
    }

    var gamesForList: [Game] {
        let q = gameSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        var list = games
        if !q.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(q)
                    || $0.genre.rawValue.localizedCaseInsensitiveContains(q)
                    || $0.platform.rawValue.localizedCaseInsensitiveContains(q)
            }
        }

        switch gameSort {
        case .nameAscending:
            return list.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .nameDescending:
            return list.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedDescending }
        case .playtimeHigh:
            return list.sorted { gameHours(for: $0.id) > gameHours(for: $1.id) }
        case .playtimeLow:
            return list.sorted { gameHours(for: $0.id) < gameHours(for: $1.id) }
        case .sessionsHigh:
            return list.sorted { gameSessionsCount(for: $0.id) > gameSessionsCount(for: $1.id) }
        case .favoriteFirst:
            return list.sorted {
                if $0.isFavorite != $1.isFavorite { return $0.isFavorite && !$1.isFavorite }
                return $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
            }
        case .createdNewest:
            return list.sorted { $0.createdAt > $1.createdAt }
        }
    }

    var allAchievementTags: [String] {
        var seen = Set<String>()
        var ordered: [String] = []
        for achievement in achievements {
            for raw in achievement.tags {
                let t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !t.isEmpty else { continue }
                let key = t.lowercased()
                if seen.insert(key).inserted {
                    ordered.append(t)
                }
            }
        }
        return ordered.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    var achievementsForList: [Achievement] {
        var result = achievements

        switch selectedFilter {
        case .unlocked:
            result = result.filter(\.isUnlocked)
        case .locked:
            result = result.filter { !$0.isUnlocked }
        case nil:
            break
        }

        let q = achievementSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if !q.isEmpty {
            result = result.filter { achievement in
                achievement.name.localizedCaseInsensitiveContains(q)
                    || achievement.description.localizedCaseInsensitiveContains(q)
                    || achievement.gameName.localizedCaseInsensitiveContains(q)
                    || achievement.tags.contains { $0.localizedCaseInsensitiveContains(q) }
                    || (achievement.rarity?.localizedCaseInsensitiveContains(q) ?? false)
            }
        }

        if let tag = selectedAchievementTag?.trimmingCharacters(in: .whitespacesAndNewlines), !tag.isEmpty {
            result = result.filter { a in
                a.tags.contains { $0.trimmingCharacters(in: .whitespacesAndNewlines).localizedCaseInsensitiveCompare(tag) == .orderedSame }
            }
        }

        switch achievementSort {
        case .nameAscending:
            result.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .nameDescending:
            result.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedDescending }
        case .gameName:
            result.sort { $0.gameName.localizedCaseInsensitiveCompare($1.gameName) == .orderedAscending }
        case .unlockedFirst:
            result.sort { lhs, rhs in
                if lhs.isUnlocked != rhs.isUnlocked { return lhs.isUnlocked && !rhs.isUnlocked }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        case .lockedFirst:
            result.sort { lhs, rhs in
                if lhs.isUnlocked != rhs.isUnlocked { return !lhs.isUnlocked && rhs.isUnlocked }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        case .dateUnlockedNewest:
            result.sort { lhs, rhs in
                switch (lhs.dateUnlocked, rhs.dateUnlocked) {
                case let (l?, r?): return l > r
                case (_?, nil): return true
                case (nil, _?): return false
                default: return lhs.name < rhs.name
                }
            }
        case .dateUnlockedOldest:
            result.sort { lhs, rhs in
                switch (lhs.dateUnlocked, rhs.dateUnlocked) {
                case let (l?, r?): return l < r
                case (_?, nil): return true
                case (nil, _?): return false
                default: return lhs.name < rhs.name
                }
            }
        }

        return result
    }

    struct WeeklyActivity: Identifiable {
        let id: String
        let day: String
        let hours: Int
    }

    var weeklyActivity: [WeeklyActivity] {
        let calendar = Calendar.current
        let today = Date()
        let weekDays = (0..<7).compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }.reversed()

        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        formatter.locale = Locale(identifier: "en_US_POSIX")

        return weekDays.map { date in
            let minutes = sessions
                .filter { calendar.isDate($0.startTime, inSameDayAs: date) }
                .reduce(0) { $0 + $1.duration }
            let dayLabel = formatter.string(from: date)
            let idKey = ISO8601DateFormatter().string(from: date)
            return WeeklyActivity(id: idKey, day: dayLabel, hours: minutes / 60)
        }
    }

    struct TopGame: Identifiable {
        let id: UUID
        let name: String
        let hours: Int
    }

    var topGames: [TopGame] {
        let grouped = Dictionary(grouping: sessions, by: \.gameId)

        return grouped.map { gameId, gameSessions in
            let game = games.first { $0.id == gameId }
            let hours = gameSessions.reduce(0) { $0 + $1.duration } / 60
            return TopGame(id: gameId, name: game?.name ?? "Unknown", hours: hours)
        }
        .sorted { $0.hours > $1.hours }
        .prefix(5)
        .map { $0 }
    }

    struct TopGenre: Identifiable {
        let id: GameGenre
        let name: String
        let icon: String
        let hours: Int
    }

    var topGenres: [TopGenre] {
        let grouped = Dictionary(grouping: sessions) { session in
            games.first { $0.id == session.gameId }?.genre ?? .other
        }

        return grouped.map { genre, genreSessions in
            let hours = genreSessions.reduce(0) { $0 + $1.duration } / 60
            return TopGenre(id: genre, name: genre.rawValue, icon: genre.icon, hours: hours)
        }
        .sorted { $0.hours > $1.hours }
        .prefix(5)
        .map { $0 }
    }

    func gameHours(for gameId: UUID) -> Int {
        sessions.filter { $0.gameId == gameId }.reduce(0) { $0 + $1.duration } / 60
    }

    func gameSessionsCount(for gameId: UUID) -> Int {
        sessions.filter { $0.gameId == gameId }.count
    }

    func addGame(_ game: Game) {
        games.append(game)
        saveToUserDefaults()
    }

    func deleteGame(_ game: Game) {
        games.removeAll { $0.id == game.id }
        sessions.removeAll { $0.gameId == game.id }
        achievements.removeAll { $0.gameId == game.id }
        saveToUserDefaults()
    }

    func toggleFavoriteGame(_ game: Game) {
        if let index = games.firstIndex(where: { $0.id == game.id }) {
            games[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func startSession(gameId: UUID, gameName: String, notes: String?) {
        let session = GameSession(
            id: UUID(),
            gameId: gameId,
            gameName: gameName,
            startTime: Date(),
            endTime: nil,
            duration: 0,
            notes: notes,
            achievements: [],
            rating: nil,
            isFavorite: false,
            createdAt: Date()
        )

        activeSession = session
        saveToUserDefaults()
    }

    func endSession(achievements achievementNames: [String], rating: Int?, notes: String?, isFavorite: Bool) {
        guard var session = activeSession else { return }

        let endTime = Date()
        let duration = Int(endTime.timeIntervalSince(session.startTime)) / 60

        session.endTime = endTime
        session.duration = max(duration, 0)
        session.achievements = achievementNames.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        session.rating = rating
        session.notes = notes
        session.isFavorite = isFavorite

        sessions.append(session)
        activeSession = nil

        for rawName in session.achievements {
            let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
            let exists = achievements.contains {
                $0.name == name && $0.gameId == session.gameId
            }
            if exists { continue }
            let achievement = Achievement(
                id: UUID(),
                name: name,
                description: "",
                gameId: session.gameId,
                gameName: session.gameName,
                dateUnlocked: Date(),
                isUnlocked: true,
                rarity: nil,
                tags: []
            )
            achievements.append(achievement)
        }

        saveToUserDefaults()
    }

    func deleteSession(_ session: GameSession) {
        sessions.removeAll { $0.id == session.id }
        saveToUserDefaults()
    }

    func updateSession(_ updated: GameSession) {
        guard let index = sessions.firstIndex(where: { $0.id == updated.id }) else { return }
        sessions[index] = updated
        saveToUserDefaults()
    }

    func toggleFavoriteSession(_ session: GameSession) {
        if let index = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[index].isFavorite.toggle()
            saveToUserDefaults()
        }
    }

    func addAchievement(_ achievement: Achievement) {
        achievements.append(achievement)
        saveToUserDefaults()
    }

    func updateAchievement(_ achievement: Achievement) {
        if let index = achievements.firstIndex(where: { $0.id == achievement.id }) {
            achievements[index] = achievement
            saveToUserDefaults()
        }
    }

    func deleteAchievement(_ achievement: Achievement) {
        achievements.removeAll { $0.id == achievement.id }
        saveToUserDefaults()
    }

    func toggleAchievement(_ achievement: Achievement) {
        if let index = achievements.firstIndex(where: { $0.id == achievement.id }) {
            achievements[index].isUnlocked.toggle()
            if achievements[index].isUnlocked {
                achievements[index].dateUnlocked = Date()
            } else {
                achievements[index].dateUnlocked = nil
            }
            saveToUserDefaults()
        }
    }

    private let gamesKey = "sessionlog_games"
    private let sessionsKey = "sessionlog_sessions"
    private let achievementsKey = "sessionlog_achievements"
    private let goalsKey = "sessionlog_goals"
    private let activeSessionKey = "sessionlog_active_session"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(games) {
            UserDefaults.standard.set(encoded, forKey: gamesKey)
        }
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: sessionsKey)
        }
        if let encoded = try? JSONEncoder().encode(achievements) {
            UserDefaults.standard.set(encoded, forKey: achievementsKey)
        }
        if let encoded = try? JSONEncoder().encode(goals) {
            UserDefaults.standard.set(encoded, forKey: goalsKey)
        }
        if let active = activeSession, let encoded = try? JSONEncoder().encode(active) {
            UserDefaults.standard.set(encoded, forKey: activeSessionKey)
        } else {
            UserDefaults.standard.removeObject(forKey: activeSessionKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: gamesKey),
           let decoded = try? JSONDecoder().decode([Game].self, from: data) {
            games = decoded
        }

        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([GameSession].self, from: data) {
            sessions = decoded
        }

        if let data = UserDefaults.standard.data(forKey: achievementsKey),
           let decoded = try? JSONDecoder().decode([Achievement].self, from: data) {
            achievements = decoded
        }

        if let data = UserDefaults.standard.data(forKey: goalsKey),
           let decoded = try? JSONDecoder().decode([GameGoal].self, from: data) {
            goals = decoded
        }

        if let data = UserDefaults.standard.data(forKey: activeSessionKey),
           let decoded = try? JSONDecoder().decode(GameSession.self, from: data),
           decoded.isActive {
            activeSession = decoded
        } else {
            activeSession = nil
        }

        if games.isEmpty {
            loadDemoData()
        }
    }

    private func loadDemoData() {
        let game1 = Game(
            id: UUID(),
            name: "The Witcher 3",
            genre: .rpg,
            platform: .pc,
            developer: "CD Projekt Red",
            publisher: "CD Projekt",
            releaseYear: 2015,
            coverImage: nil,
            notes: nil,
            isFavorite: true,
            createdAt: Date()
        )

        let game2 = Game(
            id: UUID(),
            name: "Cyberpunk 2077",
            genre: .rpg,
            platform: .pc,
            developer: "CD Projekt Red",
            publisher: "CD Projekt",
            releaseYear: 2020,
            coverImage: nil,
            notes: nil,
            isFavorite: false,
            createdAt: Date()
        )

        games = [game1, game2]

        let session1 = GameSession(
            id: UUID(),
            gameId: game1.id,
            gameName: game1.name,
            startTime: Date().addingTimeInterval(-86400 * 2),
            endTime: Date().addingTimeInterval(-86400 * 2 + 7200),
            duration: 120,
            notes: "Story progress",
            achievements: ["Professional", "World saver"],
            rating: 5,
            isFavorite: true,
            createdAt: Date()
        )

        sessions = [session1]

        let achievement = Achievement(
            id: UUID(),
            name: "Professional",
            description: "Complete 50 side quests",
            gameId: game1.id,
            gameName: game1.name,
            dateUnlocked: Date().addingTimeInterval(-86400),
            isUnlocked: true,
            rarity: "Rare",
            tags: ["Story", "Side quests"]
        )

        achievements = [achievement]
        saveToUserDefaults()
    }
}
