//
//  GamePlatform.swift
//  129SessionLog
//

import Foundation

enum GamePlatform: String, CaseIterable, Codable {
    case pc = "PC"
    case playstation = "PlayStation"
    case xbox = "Xbox"
    case nintendo = "Nintendo"
    case mobile = "Mobile"
    case other = "Other"

    var icon: String {
        switch self {
        case .pc: return "desktopcomputer"
        case .playstation, .xbox, .nintendo: return "gamecontroller.fill"
        case .mobile: return "iphone"
        case .other: return "gamecontroller"
        }
    }
}
