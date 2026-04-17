//
//  Achievement.swift
//  129SessionLog
//

import Foundation

struct Achievement: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var description: String
    /// `nil` means a general / all-games achievement.
    var gameId: UUID?
    var gameName: String
    var dateUnlocked: Date?
    var isUnlocked: Bool
    var rarity: String?
    var tags: [String]

    init(
        id: UUID,
        name: String,
        description: String,
        gameId: UUID?,
        gameName: String,
        dateUnlocked: Date?,
        isUnlocked: Bool,
        rarity: String?,
        tags: [String] = []
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.gameId = gameId
        self.gameName = gameName
        self.dateUnlocked = dateUnlocked
        self.isUnlocked = isUnlocked
        self.rarity = rarity
        self.tags = tags
    }

    enum CodingKeys: String, CodingKey {
        case id, name, description, gameId, gameName, dateUnlocked, isUnlocked, rarity, tags
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        description = try c.decodeIfPresent(String.self, forKey: .description) ?? ""
        gameId = try c.decodeIfPresent(UUID.self, forKey: .gameId)
        gameName = try c.decode(String.self, forKey: .gameName)
        dateUnlocked = try c.decodeIfPresent(Date.self, forKey: .dateUnlocked)
        isUnlocked = try c.decode(Bool.self, forKey: .isUnlocked)
        rarity = try c.decodeIfPresent(String.self, forKey: .rarity)
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(description, forKey: .description)
        try c.encodeIfPresent(gameId, forKey: .gameId)
        try c.encode(gameName, forKey: .gameName)
        try c.encodeIfPresent(dateUnlocked, forKey: .dateUnlocked)
        try c.encode(isUnlocked, forKey: .isUnlocked)
        try c.encodeIfPresent(rarity, forKey: .rarity)
        try c.encode(tags, forKey: .tags)
    }

    static let generalGameName = "All games"
}
