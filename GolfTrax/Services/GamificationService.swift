import Foundation
import SwiftData

struct GamificationService {

    // MARK: - Handicap Calculation

    /// Calculate score differential for a single round using USGA formula.
    /// Returns nil if any played nine lacks course rating or slope rating.
    static func scoreDifferential(for round: Round) -> Double? {
        guard let tee = round.tee else { return nil }
        let playedSets = round.playedNineHoleSets
        guard !playedSets.isEmpty else { return nil }

        let ninesPlayed = Double(playedSets.count)
        let scorePerNine = Double(round.totalScore) / ninesPlayed

        var nineDifferentials: [Double] = []
        for set in playedSets {
            guard let ty = tee.teeYardage(for: set),
                  let courseRating = ty.courseRating,
                  let slopeRating = ty.slopeRating,
                  slopeRating > 0 else {
                return nil
            }
            let nineDiff = (scorePerNine - courseRating) * (113.0 / Double(slopeRating))
            nineDifferentials.append(nineDiff)
        }

        if round.roundType == .nineHoles {
            guard let diff = nineDifferentials.first else { return nil }
            return diff * 2.0
        } else {
            return nineDifferentials.reduce(0, +)
        }
    }

    /// Handicap Index from the most recent qualifying rounds using USGA sliding scale.
    /// Returns nil if fewer than 3 qualifying differentials.
    static func handicapIndex(from rounds: [Round]) -> Double? {
        let sorted = rounds
            .sorted { $0.date > $1.date }

        let recentRounds = Array(sorted.prefix(20))
        let differentials = recentRounds.compactMap { scoreDifferential(for: $0) }

        guard differentials.count >= 3 else { return nil }

        let countToUse: Int
        switch differentials.count {
        case 3...5: countToUse = 1
        case 6: countToUse = 2
        case 7...8: countToUse = 2
        case 9...10: countToUse = 3
        case 11...12: countToUse = 4
        case 13...14: countToUse = 5
        case 15...16: countToUse = 6
        case 17...18: countToUse = 7
        case 19...20: countToUse = 8
        default: countToUse = 8
        }

        let best = Array(differentials.sorted().prefix(countToUse))
        let avg = best.reduce(0, +) / Double(best.count)
        return (avg * 10).rounded() / 10
    }

    /// Determine the handicap trend by comparing current vs previous handicap.
    static func handicapTrend(from rounds: [Round]) -> HandicapTrend {
        let sorted = rounds.sorted { $0.date > $1.date }
        guard sorted.count >= 6 else { return .insufficientData }

        let currentHcp = handicapIndex(from: Array(sorted))
        let previousRounds = Array(sorted.dropFirst(1))
        let previousHcp = handicapIndex(from: previousRounds)

        guard let current = currentHcp, let previous = previousHcp else {
            return .insufficientData
        }

        let diff = current - previous
        if diff < -0.2 { return .improving }
        if diff > 0.2 { return .worsening }
        return .stable
    }

    // MARK: - XP Calculation

    /// Calculate XP earned for a newly saved round (base + bonuses, excluding badges).
    static func xpForRound(_ round: Round, allRounds: [Round]) -> Int {
        var xp = 0

        // Base XP
        xp += round.roundType == .eighteenHoles ? 100 : 60

        // Streak bonus
        if hasConsecutiveWeekStreak(round: round, allRounds: allRounds) {
            xp += 25
        }

        // Improvement bonus
        if isPersonalBest(round: round, allRounds: allRounds) {
            xp += 50
        }

        return xp
    }

    /// Process a round save: returns roundXP and any newly earned achievements.
    static func processRoundSave(
        round: Round,
        allRounds: [Round],
        allPracticeSessions: [PracticeSession] = [],
        earnedAchievements: [EarnedAchievement]
    ) -> (roundXP: Int, newAchievements: [Achievement]) {
        let roundXP = xpForRound(round, allRounds: allRounds)
        let newBadges = checkNewAchievements(
            allRounds: allRounds,
            allPracticeSessions: allPracticeSessions,
            earnedAchievements: earnedAchievements
        )
        return (roundXP, newBadges)
    }

    // MARK: - Practice XP

    /// Calculate XP earned for a practice session.
    static func xpForPractice(_ session: PracticeSession) -> Int {
        40
    }

    /// Process a practice session save: returns sessionXP and any newly earned achievements.
    static func processPracticeSave(
        session: PracticeSession,
        allRounds: [Round],
        allPracticeSessions: [PracticeSession],
        earnedAchievements: [EarnedAchievement]
    ) -> (sessionXP: Int, newAchievements: [Achievement]) {
        let sessionXP = xpForPractice(session)
        let newBadges = checkNewAchievements(
            allRounds: allRounds,
            allPracticeSessions: allPracticeSessions,
            earnedAchievements: earnedAchievements
        )
        return (sessionXP, newBadges)
    }

    // MARK: - Achievement Checking

    static func checkNewAchievements(
        allRounds: [Round],
        allPracticeSessions: [PracticeSession] = [],
        earnedAchievements: [EarnedAchievement]
    ) -> [Achievement] {
        let alreadyEarned = Set(earnedAchievements.compactMap { $0.achievement })
        var newlyEarned: [Achievement] = []

        for achievement in Achievement.allCases {
            if alreadyEarned.contains(achievement) { continue }
            if isAchievementEarned(achievement, rounds: allRounds, practiceSessions: allPracticeSessions) {
                newlyEarned.append(achievement)
            }
        }
        return newlyEarned
    }

    static func isAchievementEarned(_ achievement: Achievement, rounds: [Round], practiceSessions: [PracticeSession] = []) -> Bool {
        switch achievement {
        case .firstRound:
            return rounds.count >= 1
        case .tenRounds:
            return rounds.count >= 10
        case .twentyFiveRounds:
            return rounds.count >= 25
        case .fiftyRounds:
            return rounds.count >= 50
        case .hundredRounds:
            return rounds.count >= 100

        case .underPar:
            return rounds.contains { ($0.scoreRelativeToPar ?? 1) < 0 }
        case .evenPar:
            return rounds.contains { $0.scoreRelativeToPar == 0 }
        case .personalBest:
            return hasAnyPersonalBest(rounds: rounds)
        case .bogeyBreaker:
            return rounds.filter { $0.roundType == .eighteenHoles }.contains { $0.totalScore < 90 }
        case .singleDigitHandicap:
            if let hcp = handicapIndex(from: rounds) { return hcp < 10.0 }
            return false

        case .weekendWarrior:
            return hasWeekendStreak(rounds: rounds, weeks: 4)
        case .monthlyRegular:
            return hasMonthlyStreak(rounds: rounds, months: 6)
        case .allWeatherGolfer:
            let allConditions = Set(rounds.flatMap { $0.weatherConditions })
            return allConditions.count >= 4

        case .trendingDown:
            return hasHandicapDowntrend(rounds: rounds)
        case .puttMaster:
            return hasPuttMasterQualification(rounds: rounds)

        case .courseCollector5:
            return uniqueCourseCount(rounds: rounds) >= 5
        case .courseCollector10:
            return uniqueCourseCount(rounds: rounds) >= 10

        // Practice achievements
        case .firstPractice:
            return practiceSessions.count >= 1
        case .dedicatedPractitioner:
            return practiceSessions.count >= 10
        case .wellRounded:
            return practiceSessions.contains { session in
                let types = Set(session.activities)
                return types.count >= PracticeActivity.allCases.count
            }
        }
    }

    // MARK: - Stats Helpers

    /// Number of consecutive weeks with at least one round, counting back from this week.
    static func currentWeekStreak(rounds: [Round]) -> Int {
        let calendar = Calendar.current
        let now = Date()
        guard let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start else {
            return 0
        }

        var streak = 0
        var checkDate = currentWeekStart

        while true {
            let weekEnd = calendar.date(byAdding: .weekOfYear, value: 1, to: checkDate) ?? checkDate
            let hasRound = rounds.contains { $0.date >= checkDate && $0.date < weekEnd }

            if hasRound {
                streak += 1
                guard let prevWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: checkDate) else { break }
                checkDate = prevWeek
            } else if checkDate == currentWeekStart {
                // Current week may not have a round yet, check previous
                guard let prevWeek = calendar.date(byAdding: .weekOfYear, value: -1, to: checkDate) else { break }
                checkDate = prevWeek
            } else {
                break
            }
        }

        return streak
    }

    /// Number of rounds played in the current calendar month.
    static func roundsThisMonth(rounds: [Round]) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let month = calendar.component(.month, from: now)
        let year = calendar.component(.year, from: now)
        return rounds.filter {
            calendar.component(.month, from: $0.date) == month &&
            calendar.component(.year, from: $0.date) == year
        }.count
    }

    /// Average rounds played per month over the player's history.
    static func averageRoundsPerMonth(rounds: [Round]) -> Double? {
        guard let earliest = rounds.min(by: { $0.date < $1.date })?.date else { return nil }
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month], from: earliest, to: Date())
        let months = max(components.month ?? 1, 1)
        return Double(rounds.count) / Double(months)
    }

    /// Last N scores from most recent rounds.
    static func scoringTrend(rounds: [Round], last count: Int = 10) -> [Int] {
        let sorted = rounds.sorted { $0.date < $1.date }
        return Array(sorted.suffix(count).map(\.totalScore))
    }

    /// Last N scores with relative-to-par data for display.
    static func recentScoreDetails(rounds: [Round], last count: Int = 5) -> [RecentScoreData] {
        let sorted = rounds.sorted { $0.date < $1.date }
        return sorted.suffix(count).map { round in
            RecentScoreData(
                score: round.totalScore,
                relativeToPar: round.scoreRelativeToPar
            )
        }
    }

    /// Average putts per hole across all rounds that tracked putts.
    static func averagePuttsPerHole(rounds: [Round]) -> Double? {
        let roundsWithPutts = rounds.compactMap { round -> Double? in
            guard let putts = round.totalPutts else { return nil }
            let holes = round.roundType.holeCount
            guard holes > 0 else { return nil }
            return Double(putts) / Double(holes)
        }
        guard !roundsWithPutts.isEmpty else { return nil }
        return roundsWithPutts.reduce(0, +) / Double(roundsWithPutts.count)
    }

    /// Average score for 18-hole rounds.
    static func averageScore18(rounds: [Round]) -> Double? {
        let full18 = rounds.filter { $0.roundType == .eighteenHoles }
        guard !full18.isEmpty else { return nil }
        return Double(full18.map(\.totalScore).reduce(0, +)) / Double(full18.count)
    }

    /// Best score from 18-hole rounds.
    static func bestScore18(rounds: [Round]) -> Int? {
        rounds.filter { $0.roundType == .eighteenHoles }.map(\.totalScore).min()
    }

    // MARK: - Private Helpers

    private static func hasConsecutiveWeekStreak(round: Round, allRounds: [Round]) -> Bool {
        let calendar = Calendar.current
        guard let currentWeek = calendar.dateInterval(of: .weekOfYear, for: round.date),
              let prevWeekStart = calendar.date(byAdding: .weekOfYear, value: -1, to: currentWeek.start) else {
            return false
        }
        let prevWeekEnd = currentWeek.start
        return allRounds.contains { $0.id != round.id && $0.date >= prevWeekStart && $0.date < prevWeekEnd }
    }

    private static func isPersonalBest(round: Round, allRounds: [Round]) -> Bool {
        guard let courseID = round.course?.id else { return false }
        let priorRounds = allRounds.filter {
            $0.id != round.id &&
            $0.course?.id == courseID &&
            $0.roundType == round.roundType
        }
        guard let previousBest = priorRounds.map(\.totalScore).min() else { return false }
        return round.totalScore < previousBest
    }

    private static func hasAnyPersonalBest(rounds: [Round]) -> Bool {
        let courseGroups = Dictionary(grouping: rounds) { $0.course?.id }
        for (_, courseRounds) in courseGroups {
            guard courseRounds.count >= 2 else { continue }
            let sorted = courseRounds.sorted { $0.date < $1.date }
            var bestSoFar = sorted[0].totalScore
            for round in sorted.dropFirst() {
                if round.totalScore < bestSoFar {
                    return true
                }
                bestSoFar = min(bestSoFar, round.totalScore)
            }
        }
        return false
    }

    private static func hasWeekendStreak(rounds: [Round], weeks: Int) -> Bool {
        let calendar = Calendar.current
        let now = Date()

        for i in 0..<weeks {
            guard let weekStart = calendar.date(byAdding: .weekOfYear, value: -i, to: now),
                  let weekInterval = calendar.dateInterval(of: .weekOfYear, for: weekStart) else {
                return false
            }

            // Check Saturday and Sunday of this week
            let hasWeekendRound = rounds.contains { round in
                let weekday = calendar.component(.weekday, from: round.date)
                let isWeekend = weekday == 1 || weekday == 7 // Sunday or Saturday
                return isWeekend && round.date >= weekInterval.start && round.date < weekInterval.end
            }

            if !hasWeekendRound { return false }
        }
        return true
    }

    private static func hasMonthlyStreak(rounds: [Round], months: Int) -> Bool {
        let calendar = Calendar.current
        let now = Date()

        for i in 1...months {
            guard let monthDate = calendar.date(byAdding: .month, value: -i, to: now) else { return false }
            let month = calendar.component(.month, from: monthDate)
            let year = calendar.component(.year, from: monthDate)

            let hasRound = rounds.contains {
                calendar.component(.month, from: $0.date) == month &&
                calendar.component(.year, from: $0.date) == year
            }

            if !hasRound { return false }
        }
        return true
    }

    private static func hasHandicapDowntrend(rounds: [Round]) -> Bool {
        let sorted = rounds.sorted { $0.date > $1.date }
        guard sorted.count >= 6 else { return false }

        // Compute handicap at 3 successive points
        let hcp1 = handicapIndex(from: Array(sorted))
        let hcp2 = handicapIndex(from: Array(sorted.dropFirst(2)))
        let hcp3 = handicapIndex(from: Array(sorted.dropFirst(4)))

        guard let h1 = hcp1, let h2 = hcp2, let h3 = hcp3 else { return false }

        // Trending down means each newer handicap is lower
        return h1 < h2 && h2 < h3
    }

    private static func hasPuttMasterQualification(rounds: [Round]) -> Bool {
        let roundsWithPutts = rounds
            .filter { $0.totalPutts != nil }
            .sorted { $0.date > $1.date }

        let recent = Array(roundsWithPutts.prefix(5))
        guard recent.count >= 5 else { return false }

        let avgPerHole = recent.compactMap { round -> Double? in
            guard let putts = round.totalPutts else { return nil }
            let holes = round.roundType.holeCount
            guard holes > 0 else { return nil }
            return Double(putts) / Double(holes)
        }

        guard avgPerHole.count == 5 else { return false }
        let avg = avgPerHole.reduce(0, +) / Double(avgPerHole.count)
        return avg < 1.67
    }

    private static func uniqueCourseCount(rounds: [Round]) -> Int {
        Set(rounds.compactMap { $0.course?.id }).count
    }
}

struct RecentScoreData: Identifiable {
    let id = UUID()
    let score: Int
    let relativeToPar: Int?
}

enum HandicapTrend {
    case improving
    case worsening
    case stable
    case insufficientData
}
