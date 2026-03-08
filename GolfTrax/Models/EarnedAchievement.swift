import Foundation
import SwiftData

@Model
final class EarnedAchievement {
    var id: UUID
    var achievementID: String
    var dateEarned: Date
    var xpAwarded: Int

    var achievement: Achievement? {
        Achievement(rawValue: achievementID)
    }

    init(achievementID: String, xpAwarded: Int) {
        self.id = UUID()
        self.achievementID = achievementID
        self.dateEarned = Date()
        self.xpAwarded = xpAwarded
    }
}
