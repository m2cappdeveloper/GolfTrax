import Foundation
import SwiftData

@Model
final class Friend {
    var id: UUID
    var cloudRecordName: String
    var inviteCode: String
    var displayName: String
    var handicapIndex: Double?
    var levelRawValue: String
    var totalXP: Int
    var totalRounds: Int
    var averageScore: Double?
    var bestScore: Int?
    var currentWeekStreak: Int
    var earnedBadgeCount: Int
    var totalPracticeSessions: Int?
    var practiceSessionsThisWeek: Int?
    var addedDate: Date
    var lastFetched: Date

    var level: PlayerLevel {
        PlayerLevel(rawValue: levelRawValue) ?? .bronze
    }

    init(
        cloudRecordName: String = "",
        inviteCode: String = "",
        displayName: String = "",
        handicapIndex: Double? = nil,
        levelRawValue: String = "bronze",
        totalXP: Int = 0,
        totalRounds: Int = 0,
        averageScore: Double? = nil,
        bestScore: Int? = nil,
        currentWeekStreak: Int = 0,
        earnedBadgeCount: Int = 0,
        totalPracticeSessions: Int? = nil,
        practiceSessionsThisWeek: Int? = nil
    ) {
        self.id = UUID()
        self.cloudRecordName = cloudRecordName
        self.inviteCode = inviteCode
        self.displayName = displayName
        self.handicapIndex = handicapIndex
        self.levelRawValue = levelRawValue
        self.totalXP = totalXP
        self.totalRounds = totalRounds
        self.averageScore = averageScore
        self.bestScore = bestScore
        self.currentWeekStreak = currentWeekStreak
        self.earnedBadgeCount = earnedBadgeCount
        self.totalPracticeSessions = totalPracticeSessions
        self.practiceSessionsThisWeek = practiceSessionsThisWeek
        self.addedDate = Date()
        self.lastFetched = Date()
    }

    /// Update cached data from CloudKit record fields
    func updateFrom(
        displayName: String,
        handicapIndex: Double?,
        levelRawValue: String,
        totalXP: Int,
        totalRounds: Int,
        averageScore: Double?,
        bestScore: Int?,
        currentWeekStreak: Int,
        earnedBadgeCount: Int,
        totalPracticeSessions: Int,
        practiceSessionsThisWeek: Int
    ) {
        self.displayName = displayName
        self.handicapIndex = handicapIndex
        self.levelRawValue = levelRawValue
        self.totalXP = totalXP
        self.totalRounds = totalRounds
        self.averageScore = averageScore
        self.bestScore = bestScore
        self.currentWeekStreak = currentWeekStreak
        self.earnedBadgeCount = earnedBadgeCount
        self.totalPracticeSessions = totalPracticeSessions
        self.practiceSessionsThisWeek = practiceSessionsThisWeek
        self.lastFetched = Date()
    }
}
