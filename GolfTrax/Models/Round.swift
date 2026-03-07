import Foundation
import SwiftData

@Model
final class Round {
    var id: UUID
    var date: Date
    var totalScore: Int
    var totalPutts: Int?
    var penaltyStrokes: Int?
    var mulligans: Int?
    var isSimulatorRound: Bool
    var notes: String
    var roundType: RoundType = RoundType.full18

    var course: Course?
    var tee: Tee?

    var externalID: String?
    var isShared: Bool

    init(
        course: Course,
        tee: Tee,
        totalScore: Int,
        roundType: RoundType = .full18,
        isSimulatorRound: Bool = false
    ) {
        self.id = UUID()
        self.date = Date()
        self.totalScore = totalScore
        self.roundType = roundType
        self.isSimulatorRound = isSimulatorRound
        self.notes = ""
        self.course = course
        self.tee = tee
        self.isShared = false
    }

    var scoreRelativeToPar: Int? {
        guard let tee else { return nil }
        switch roundType {
        case .front9:
            if let front9Par = tee.front9Par {
                return totalScore - front9Par
            }
            return totalScore - tee.totalPar / 2
        case .back9:
            if let back9Par = tee.back9Par {
                return totalScore - back9Par
            }
            return totalScore - tee.totalPar / 2
        case .full18:
            return totalScore - tee.totalPar
        }
    }

    var scoreRelativeToParDisplay: String {
        guard let diff = scoreRelativeToPar else { return "\(totalScore)" }
        if diff == 0 { return "E" }
        if diff > 0 { return "+\(diff)" }
        return "\(diff)"
    }
}
