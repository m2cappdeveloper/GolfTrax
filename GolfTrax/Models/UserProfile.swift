import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var totalXP: Int
    var createdAt: Date

    var level: PlayerLevel {
        PlayerLevel.from(xp: totalXP)
    }

    var xpProgressInCurrentLevel: Double {
        guard let next = level.next else { return 1.0 }
        let base = level.xpThreshold
        let range = next.xpThreshold - base
        guard range > 0 else { return 1.0 }
        return Double(totalXP - base) / Double(range)
    }

    var xpForCurrentLevelRange: String {
        let base = level.xpThreshold
        if let next = level.next {
            return "\(totalXP - base) / \(next.xpThreshold - base) XP"
        }
        return "\(totalXP) XP"
    }

    init(name: String = "") {
        self.id = UUID()
        self.name = name
        self.totalXP = 0
        self.createdAt = Date()
    }
}
