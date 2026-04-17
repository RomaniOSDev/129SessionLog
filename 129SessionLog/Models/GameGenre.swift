//
//  GameGenre.swift
//  129SessionLog
//

import Foundation

enum GameGenre: String, CaseIterable, Codable {
    case rpg = "RPG"
    case action = "Action"
    case adventure = "Adventure"
    case strategy = "Strategy"
    case shooter = "Shooter"
    case sports = "Sports"
    case racing = "Racing"
    case simulation = "Simulation"
    case puzzle = "Puzzle"
    case mmo = "MMO"
    case indie = "Indie"
    case other = "Other"

    var icon: String {
        switch self {
        case .rpg: return "shield.fill"
        case .action: return "bolt.fill"
        case .adventure: return "map.fill"
        case .strategy: return "puzzlepiece.fill"
        case .shooter: return "target"
        case .sports: return "sportscourt.fill"
        case .racing: return "car.fill"
        case .simulation: return "cpu"
        case .puzzle: return "brain"
        case .mmo: return "person.3.fill"
        case .indie: return "star.fill"
        case .other: return "gamecontroller.fill"
        }
    }
}
