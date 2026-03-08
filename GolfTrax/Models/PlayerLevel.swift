import SwiftUI

enum PlayerLevel: String, CaseIterable, Comparable {
    case bronze
    case silver
    case gold
    case platinum
    case diamond

    var xpThreshold: Int {
        switch self {
        case .bronze: return 0
        case .silver: return 500
        case .gold: return 1500
        case .platinum: return 3500
        case .diamond: return 7000
        }
    }

    var displayName: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .bronze: return Color(red: 0.80, green: 0.50, blue: 0.20)
        case .silver: return Color(red: 0.75, green: 0.75, blue: 0.78)
        case .gold: return Color(red: 1.0, green: 0.84, blue: 0.0)
        case .platinum: return Color(red: 0.44, green: 0.60, blue: 0.74)
        case .diamond: return Color(red: 0.72, green: 0.88, blue: 1.0)
        }
    }

    var symbol: String {
        switch self {
        case .bronze: return "shield.fill"
        case .silver: return "shield.lefthalf.filled"
        case .gold: return "shield.checkered"
        case .platinum: return "star.shield.fill"
        case .diamond: return "diamond.fill"
        }
    }

    var next: PlayerLevel? {
        let all = PlayerLevel.allCases
        guard let idx = all.firstIndex(of: self), idx + 1 < all.count else { return nil }
        return all[idx + 1]
    }

    static func from(xp: Int) -> PlayerLevel {
        for level in allCases.reversed() {
            if xp >= level.xpThreshold { return level }
        }
        return .bronze
    }

    static func < (lhs: PlayerLevel, rhs: PlayerLevel) -> Bool {
        lhs.xpThreshold < rhs.xpThreshold
    }
}
