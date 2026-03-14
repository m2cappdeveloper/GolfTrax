import Foundation
import SwiftData

@Model
final class PracticeSession {
    var id: UUID
    var date: Date
    var activities: [String]
    var duration: Int?
    var notes: String

    init(activities: [PracticeActivity], duration: Int? = nil) {
        self.id = UUID()
        self.date = Date()
        self.activities = activities.map(\.rawValue)
        self.duration = duration
        self.notes = ""
    }

    var practiceActivities: [PracticeActivity] {
        activities.compactMap { PracticeActivity(rawValue: $0) }
    }
}
