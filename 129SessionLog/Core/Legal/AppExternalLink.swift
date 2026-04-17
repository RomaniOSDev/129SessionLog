//
//  AppExternalLink.swift
//  129SessionLog
//

import Foundation

enum AppExternalLink {
    case privacyPolicy
    case termsOfUse

    /// Replace with your live URLs before release.
    var url: URL? {
        switch self {
        case .privacyPolicy:
            URL(string: "https://www.termsfeed.com/live/6e93e1a3-bfda-4e1f-9951-4358d5f16afd")
        case .termsOfUse:
            URL(string: "https://www.termsfeed.com/live/7f7419c6-7f9e-42ac-89dd-6a2a1f675bf5")
        }
    }
}
