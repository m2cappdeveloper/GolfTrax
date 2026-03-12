import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var totalXP: Int
    var createdAt: Date
    var inviteCode: String
    var cloudRecordName: String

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
        self.inviteCode = UserProfile.generateInviteCode()
        self.cloudRecordName = ""
    }

    /// Ensure an invite code exists (for profiles created before this feature).
    func ensureInviteCode() {
        if inviteCode.isEmpty {
            inviteCode = UserProfile.generateInviteCode()
        }
    }

    /// Generate a unique 6-character alphanumeric invite code.
    static func generateInviteCode() -> String {
        let chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map { _ in chars.randomElement()! })
    }
}
