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
    var roundType: RoundType = RoundType.eighteenHoles
    var weatherConditions: [String]

    var course: Course?
    var tee: Tee?

    var playedNineHoleSetIDs: [String]

    var externalID: String?
    var isShared: Bool

    init(
        course: Course,
        tee: Tee,
        totalScore: Int,
        roundType: RoundType = .eighteenHoles,
        playedNineHoleSetIDs: [String] = [],
        isSimulatorRound: Bool = false
    ) {
        self.id = UUID()
        self.date = Date()
        self.totalScore = totalScore
        self.roundType = roundType
        self.playedNineHoleSetIDs = playedNineHoleSetIDs
        self.isSimulatorRound = isSimulatorRound
        self.weatherConditions = []
        self.notes = ""
        self.course = course
        self.tee = tee
        self.isShared = false
    }

    var weather: [WeatherCondition] {
        weatherConditions.compactMap { WeatherCondition(rawValue: $0) }
    }

    var playedNineHoleSets: [NineHoleSet] {
        guard let course else { return [] }
        return playedNineHoleSetIDs.compactMap { idString in
            course.nineHoleSets.first { $0.id.uuidString == idString }
        }
    }

    var parForRound: Int {
        let basePar = playedNineHoleSets.reduce(0) { $0 + $1.par }
        // 9-hole course played as 18: same nine played twice, so double the par
        if roundType == .eighteenHoles && playedNineHoleSets.count == 1 {
            return basePar * 2
        }
        return basePar
    }

    var scoreRelativeToPar: Int? {
        let par = parForRound
        guard par > 0 else { return nil }
        return totalScore - par
    }

    var scoreRelativeToParDisplay: String {
        guard let diff = scoreRelativeToPar else { return "\(totalScore)" }
        if diff == 0 { return "E" }
        if diff > 0 { return "+\(diff)" }
        return "\(diff)"
    }
}
