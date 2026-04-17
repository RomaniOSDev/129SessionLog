//
//  GameSession.swift
//  129SessionLog
//

import Foundation

struct GameSession: Identifiable, Codable, Equatable {
    let id: UUID
    let gameId: UUID
    var gameName: String
    var startTime: Date
    var endTime: Date?
    var duration: Int
    var notes: String?
    var achievements: [String]
    var rating: Int?
    var isFavorite: Bool
    let createdAt: Date

    var isActive: Bool {
        endTime == nil
    }

    var formattedDuration: String {
        let totalMinutes: Int
        if isActive {
            totalMinutes = Int(Date().timeIntervalSince(startTime)) / 60
        } else {
            totalMinutes = duration
        }
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}
