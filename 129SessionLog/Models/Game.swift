//
//  Game.swift
//  129SessionLog
//

import Foundation

struct Game: Identifiable, Codable, Equatable, Hashable {
    let id: UUID
    var name: String
    var genre: GameGenre
    var platform: GamePlatform
    var developer: String?
    var publisher: String?
    var releaseYear: Int?
    var coverImage: String?
    var notes: String?
    var isFavorite: Bool
    let createdAt: Date
}
