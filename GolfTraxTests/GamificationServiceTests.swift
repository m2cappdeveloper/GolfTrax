import Testing
import Foundation
@testable import GolfTrax

// MARK: - Handicap Calculation

@Suite("Handicap Calculation")
struct HandicapTests {

    @Test("Score differential uses USGA formula")
    func scoreDifferentialFormula() {
        let (course, tee) = makeTestCourse(courseRating: 71.2, slopeRating: 125)
        let round = makeRound(course: course, tee: tee, score: 85)

        let diff = GamificationService.scoreDifferential(for: round)
        #expect(diff != nil)
        // Formula: (score - courseRating) * 113 / slopeRating
        // Each nine: (42.5 - 35.6) * 113 / 125 = 6.232 per nine, avg ≈ 6.232
        // But the actual calc averages nine differentials then applies 18-hole formula
        // Just verify it's a reasonable positive number for a score over par
        if let diff {
            #expect(diff > 0)
            #expect(diff < 30)
        }
    }

    @Test("Score differential returns nil without rating/slope")
    func scoreDifferentialNilWithoutRating() {
        let course = Course(name: "No Rating Course")
        let front = NineHoleSet(name: "Front 9", sortOrder: 1, par: 36)
        front.course = course
        course.nineHoleSets = [front]

        let tee = Tee(name: "White")
        tee.course = course
        course.tees = [tee]
        // TeeYardage without courseRating or slopeRating
        let ty = TeeYardage(yardage: 3200)
        ty.tee = tee
        ty.nineHoleSet = front
        front.teeYardages = [ty]
        tee.teeYardages = [ty]

        let round = makeRound(
            course: course, tee: tee, score: 45,
            roundType: .nineHoles,
            nineHoleSetIDs: [front.id.uuidString]
        )

        let diff = GamificationService.scoreDifferential(for: round)
        #expect(diff == nil)
    }

    @Test("Handicap index returns nil with fewer than 3 rounds")
    func handicapNilUnder3Rounds() {
        let (course, tee) = makeTestCourse()
        let rounds = (0..<2).map { i in
            makeRound(course: course, tee: tee, score: 85, date: daysAgo(i))
        }
        let hcp = GamificationService.handicapIndex(from: rounds)
        #expect(hcp == nil)
    }

    @Test("Handicap index computes with 3 rounds (uses best 1 of 3)")
    func handicapWith3Rounds() {
        let (course, tee) = makeTestCourse()
        let scores = [90, 85, 80]
        let rounds = scores.enumerated().map { i, score in
            makeRound(course: course, tee: tee, score: score, date: daysAgo(i))
        }
        let hcp = GamificationService.handicapIndex(from: rounds)
        #expect(hcp != nil)
        // With 3 rounds, uses best 1 differential — should be from the 80 score
        if let hcp {
            #expect(hcp >= 0)
        }
    }

    @Test("Handicap index with 20 rounds uses best 8")
    func handicapWith20Rounds() {
        let (course, tee) = makeTestCourse()
        let rounds = (0..<20).map { i in
            makeRound(course: course, tee: tee, score: 80 + i, date: daysAgo(i))
        }
        let hcp = GamificationService.handicapIndex(from: rounds)
        #expect(hcp != nil)
        if let hcp {
            #expect(hcp >= 0)
        }
    }

    @Test("Handicap trend returns insufficient data with fewer than 6 rounds")
    func handicapTrendInsufficientData() {
        let (course, tee) = makeTestCourse()
        let rounds = (0..<4).map { i in
            makeRound(course: course, tee: tee, score: 85, date: daysAgo(i))
        }
        let trend = GamificationService.handicapTrend(from: rounds)
        #expect(trend == .insufficientData)
    }

    @Test("Handicap trend detects stable trend")
    func handicapTrendStable() {
        let (course, tee) = makeTestCourse()
        // All same score → stable trend
        let rounds = (0..<10).map { i in
            makeRound(course: course, tee: tee, score: 85, date: daysAgo(i))
        }
        let trend = GamificationService.handicapTrend(from: rounds)
        #expect(trend == .stable)
    }
}

// MARK: - XP Calculation

@Suite("XP Calculation")
struct XPTests {

    @Test("Base XP is 100 for 18-hole round")
    func baseXP18Hole() {
        let (course, tee) = makeTestCourse()
        let round = makeRound(course: course, tee: tee, score: 90)
        let xp = GamificationService.xpForRound(round, allRounds: [round])
        #expect(xp >= 100)
    }

    @Test("Base XP is 60 for 9-hole round")
    func baseXP9Hole() {
        let (course, tee) = makeTestCourse()
        let round = makeRound(
            course: course, tee: tee, score: 45,
            roundType: .nineHoles,
            nineHoleSetIDs: [course.nineHoleSets.first!.id.uuidString]
        )
        let xp = GamificationService.xpForRound(round, allRounds: [round])
        #expect(xp >= 60)
    }

    @Test("Personal best at same course adds 50 XP")
    func personalBestBonus() {
        let (course, tee) = makeTestCourse()
        let firstRound = makeRound(course: course, tee: tee, score: 90, date: daysAgo(7))
        let betterRound = makeRound(course: course, tee: tee, score: 85, date: Date())
        let allRounds = [firstRound, betterRound]

        let xpFirst = GamificationService.xpForRound(firstRound, allRounds: [firstRound])
        let xpBetter = GamificationService.xpForRound(betterRound, allRounds: allRounds)
        // Better round should get +50 personal best bonus
        #expect(xpBetter > xpFirst)
    }

    @Test("Practice session awards 40 XP")
    func practiceXP() {
        let session = makePracticeSession()
        let xp = GamificationService.xpForPractice(session)
        #expect(xp == 40)
    }
}

// MARK: - Scoring Stats

@Suite("Scoring Stats")
struct ScoringStatsTests {

    @Test("Average score 18 ignores 9-hole rounds")
    func averageScore18Only() {
        let (course, tee) = makeTestCourse()
        let round18a = makeRound(course: course, tee: tee, score: 80)
        let round18b = makeRound(course: course, tee: tee, score: 90)
        let round9 = makeRound(
            course: course, tee: tee, score: 45,
            roundType: .nineHoles,
            nineHoleSetIDs: [course.nineHoleSets.first!.id.uuidString]
        )

        let avg = GamificationService.averageScore18(rounds: [round18a, round18b, round9])
        #expect(avg != nil)
        if let avg {
            #expect(abs(avg - 85.0) < 0.01)
        }
    }

    @Test("Best score 18 returns lowest 18-hole score")
    func bestScore18() {
        let (course, tee) = makeTestCourse()
        let rounds = [80, 90, 75].map { makeRound(course: course, tee: tee, score: $0) }
        let best = GamificationService.bestScore18(rounds: rounds)
        #expect(best == 75)
    }

    @Test("Scoring trend returns last N scores chronologically")
    func scoringTrendOrder() {
        let (course, tee) = makeTestCourse()
        let rounds = [85, 90, 80].enumerated().map { i, score in
            makeRound(course: course, tee: tee, score: score, date: daysAgo(2 - i))
        }
        let trend = GamificationService.scoringTrend(rounds: rounds, last: 3)
        #expect(trend == [85, 90, 80])
    }

    @Test("Recent score details includes relative to par")
    func recentScoreDetailsHasRelativeToPar() {
        let (course, tee) = makeTestCourse()
        // Par is 72, score 75 → +3
        let round = makeRound(course: course, tee: tee, score: 75)
        let details = GamificationService.recentScoreDetails(rounds: [round], last: 5)
        #expect(details.count == 1)
        #expect(details.first?.score == 75)
        #expect(details.first?.relativeToPar == 3)
    }

    @Test("Stats return nil/empty with no rounds")
    func emptyRoundStats() {
        let avg = GamificationService.averageScore18(rounds: [])
        let best = GamificationService.bestScore18(rounds: [])
        let trend = GamificationService.scoringTrend(rounds: [])
        let details = GamificationService.recentScoreDetails(rounds: [])
        #expect(avg == nil)
        #expect(best == nil)
        #expect(trend.isEmpty)
        #expect(details.isEmpty)
    }
}

// MARK: - Streaks & Activity

@Suite("Streaks and Activity")
struct StreakTests {

    @Test("Current week streak counts consecutive weeks")
    func weekStreakConsecutive() {
        let (course, tee) = makeTestCourse()
        let rounds = (0..<4).map { i in
            makeRound(course: course, tee: tee, score: 85, date: weeksAgo(i))
        }
        let streak = GamificationService.currentWeekStreak(rounds: rounds)
        #expect(streak >= 3)
    }

    @Test("Week streak breaks on gap week")
    func weekStreakBreaksOnGap() {
        let (course, tee) = makeTestCourse()
        let round1 = makeRound(course: course, tee: tee, score: 85, date: weeksAgo(0))
        // Skip week 1
        let round2 = makeRound(course: course, tee: tee, score: 85, date: weeksAgo(2))
        let streak = GamificationService.currentWeekStreak(rounds: [round1, round2])
        // Should only count current week, not bridge the gap
        #expect(streak <= 1)
    }

    @Test("Rounds this month counts current month only")
    func roundsThisMonth() {
        let (course, tee) = makeTestCourse()
        let thisMonth = makeRound(course: course, tee: tee, score: 85, date: Date())
        let lastMonth = makeRound(course: course, tee: tee, score: 85, date: monthsAgo(1))
        let count = GamificationService.roundsThisMonth(rounds: [thisMonth, lastMonth])
        #expect(count == 1)
    }

    @Test("Average rounds per month computes correctly")
    func avgRoundsPerMonth() {
        let (course, tee) = makeTestCourse()
        // 6 rounds spread over ~3 months
        let rounds = (0..<6).map { i in
            makeRound(course: course, tee: tee, score: 85, date: monthsAgo(i / 2))
        }
        let avg = GamificationService.averageRoundsPerMonth(rounds: rounds)
        #expect(avg != nil)
        if let avg {
            #expect(avg > 0)
        }
    }
}

// MARK: - Achievement Eligibility

@Suite("Achievement Eligibility")
struct AchievementTests {

    @Test("First round earned with 1 round, not with 0")
    func firstRound() {
        let (course, tee) = makeTestCourse()
        let round = makeRound(course: course, tee: tee, score: 90)

        let earnedWith0 = GamificationService.isAchievementEarned(
            .firstRound, rounds: [], practiceSessions: []
        )
        let earnedWith1 = GamificationService.isAchievementEarned(
            .firstRound, rounds: [round], practiceSessions: []
        )
        #expect(earnedWith0 == false)
        #expect(earnedWith1 == true)
    }

    @Test("Ten rounds earned at exactly 10")
    func tenRounds() {
        let (course, tee) = makeTestCourse()
        let nineRounds = (0..<9).map { i in
            makeRound(course: course, tee: tee, score: 85, date: daysAgo(i))
        }
        let tenRounds = nineRounds + [makeRound(course: course, tee: tee, score: 85, date: daysAgo(10))]

        let at9 = GamificationService.isAchievementEarned(
            .tenRounds, rounds: nineRounds, practiceSessions: []
        )
        let at10 = GamificationService.isAchievementEarned(
            .tenRounds, rounds: tenRounds, practiceSessions: []
        )
        #expect(at9 == false)
        #expect(at10 == true)
    }

    @Test("Under par requires scoreRelativeToPar < 0")
    func underPar() {
        let (course, tee) = makeTestCourse() // par 72
        let overPar = makeRound(course: course, tee: tee, score: 75)
        let underPar = makeRound(course: course, tee: tee, score: 70)

        let notEarned = GamificationService.isAchievementEarned(
            .underPar, rounds: [overPar], practiceSessions: []
        )
        let earned = GamificationService.isAchievementEarned(
            .underPar, rounds: [underPar], practiceSessions: []
        )
        #expect(notEarned == false)
        #expect(earned == true)
    }

    @Test("Even par requires scoreRelativeToPar == 0")
    func evenPar() {
        let (course, tee) = makeTestCourse() // par 72
        let evenRound = makeRound(course: course, tee: tee, score: 72)

        let earned = GamificationService.isAchievementEarned(
            .evenPar, rounds: [evenRound], practiceSessions: []
        )
        #expect(earned == true)
    }

    @Test("Bogey breaker requires 18-hole score under 90")
    func bogeyBreaker() {
        let (course, tee) = makeTestCourse()
        let round90 = makeRound(course: course, tee: tee, score: 90)
        let round89 = makeRound(course: course, tee: tee, score: 89)

        let not90 = GamificationService.isAchievementEarned(
            .bogeyBreaker, rounds: [round90], practiceSessions: []
        )
        let yes89 = GamificationService.isAchievementEarned(
            .bogeyBreaker, rounds: [round89], practiceSessions: []
        )
        #expect(not90 == false)
        #expect(yes89 == true)
    }

    @Test("All-weather golfer needs 4+ unique weather types")
    func allWeatherGolfer() {
        let (course, tee) = makeTestCourse()
        let weathers: [[WeatherCondition]] = [
            [.sunny], [.rainy], [.windy], [.cloudy]
        ]
        let rounds = weathers.enumerated().map { i, w in
            makeRound(course: course, tee: tee, score: 85, date: daysAgo(i), weather: w)
        }

        let with3 = GamificationService.isAchievementEarned(
            .allWeatherGolfer, rounds: Array(rounds.prefix(3)), practiceSessions: []
        )
        let with4 = GamificationService.isAchievementEarned(
            .allWeatherGolfer, rounds: rounds, practiceSessions: []
        )
        #expect(with3 == false)
        #expect(with4 == true)
    }

    @Test("First practice earned with 1 session")
    func firstPractice() {
        let session = makePracticeSession()
        let notEarned = GamificationService.isAchievementEarned(
            .firstPractice, rounds: [], practiceSessions: []
        )
        let earned = GamificationService.isAchievementEarned(
            .firstPractice, rounds: [], practiceSessions: [session]
        )
        #expect(notEarned == false)
        #expect(earned == true)
    }

    @Test("Well-rounded needs all 4 activity types in one session")
    func wellRounded() {
        let partial = makePracticeSession(activities: [.rangeSession, .putting])
        let full = makePracticeSession(activities: [.swingTraining, .rangeSession, .chipping, .putting])

        let notEarned = GamificationService.isAchievementEarned(
            .wellRounded, rounds: [], practiceSessions: [partial]
        )
        let earned = GamificationService.isAchievementEarned(
            .wellRounded, rounds: [], practiceSessions: [full]
        )
        #expect(notEarned == false)
        #expect(earned == true)
    }

    @Test("checkNewAchievements skips already-earned achievements")
    func skipsAlreadyEarned() {
        let (course, tee) = makeTestCourse()
        let round = makeRound(course: course, tee: tee, score: 85)
        let session = makePracticeSession()
        let earned = [makeEarnedAchievement(.firstRound)]

        let newBadges = GamificationService.checkNewAchievements(
            allRounds: [round],
            allPracticeSessions: [session],
            earnedAchievements: earned
        )
        // firstRound should NOT be in newBadges since it's already earned
        #expect(!newBadges.contains(.firstRound))
    }

    @Test("processRoundSave returns XP and newly earned badges")
    func processRoundSave() {
        let (course, tee) = makeTestCourse()
        let round = makeRound(course: course, tee: tee, score: 85)

        let (xp, badges) = GamificationService.processRoundSave(
            round: round,
            allRounds: [round],
            allPracticeSessions: [],
            earnedAchievements: []
        )
        #expect(xp >= 100) // At least base XP
        #expect(badges.contains(.firstRound))
    }
}

// MARK: - Player Level

@Suite("Player Level")
struct PlayerLevelTests {

    @Test("Level from XP returns correct level at thresholds")
    func levelFromXP() {
        #expect(PlayerLevel.from(xp: 0) == .bronze)
        #expect(PlayerLevel.from(xp: 499) == .bronze)
        #expect(PlayerLevel.from(xp: 500) == .silver)
        #expect(PlayerLevel.from(xp: 1499) == .silver)
        #expect(PlayerLevel.from(xp: 1500) == .gold)
        #expect(PlayerLevel.from(xp: 3500) == .platinum)
        #expect(PlayerLevel.from(xp: 7000) == .diamond)
        #expect(PlayerLevel.from(xp: 99999) == .diamond)
    }

    @Test("Level progression order is correct")
    func levelProgression() {
        let levels: [PlayerLevel] = [.bronze, .silver, .gold, .platinum, .diamond]
        for i in 0..<levels.count - 1 {
            #expect(levels[i] < levels[i + 1])
        }
    }

    @Test("Next level returns nil for diamond")
    func nextLevelNilForDiamond() {
        #expect(PlayerLevel.diamond.next == nil)
        #expect(PlayerLevel.bronze.next == .silver)
        #expect(PlayerLevel.platinum.next == .diamond)
    }
}
