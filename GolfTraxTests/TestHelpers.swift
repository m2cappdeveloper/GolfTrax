import Foundation
@testable import GolfTrax

// MARK: - Test Factory Helpers

/// Creates a fully wired Course with 2 NineHoleSets, a Tee, and TeeYardages.
/// Returns (course, tee) so tests can build rounds against it.
func makeTestCourse(
    name: String = "Test Course",
    frontPar: Int = 36,
    backPar: Int = 36,
    courseRating: Double = 71.2,
    slopeRating: Int = 125
) -> (course: Course, tee: Tee) {
    let course = Course(name: name)

    let front = NineHoleSet(name: "Front 9", sortOrder: 1, par: frontPar)
    let back = NineHoleSet(name: "Back 9", sortOrder: 2, par: backPar)
    front.course = course
    back.course = course
    course.nineHoleSets = [front, back]

    let tee = Tee(name: "White")
    tee.course = course
    course.tees = [tee]

    let frontYardage = TeeYardage(
        yardage: 3200,
        courseRating: courseRating / 2,
        slopeRating: slopeRating
    )
    frontYardage.tee = tee
    frontYardage.nineHoleSet = front
    front.teeYardages = [frontYardage]

    let backYardage = TeeYardage(
        yardage: 3300,
        courseRating: courseRating / 2,
        slopeRating: slopeRating
    )
    backYardage.tee = tee
    backYardage.nineHoleSet = back
    back.teeYardages = [backYardage]

    tee.teeYardages = [frontYardage, backYardage]

    return (course, tee)
}

/// Creates a Round with a specific date and optional overrides.
func makeRound(
    course: Course,
    tee: Tee,
    score: Int,
    date: Date = Date(),
    roundType: RoundType = .eighteenHoles,
    putts: Int? = nil,
    weather: [WeatherCondition] = [],
    nineHoleSetIDs: [String]? = nil
) -> Round {
    let setIDs: [String]
    if let ids = nineHoleSetIDs {
        setIDs = ids
    } else if roundType == .eighteenHoles {
        setIDs = course.nineHoleSets.map { $0.id.uuidString }
    } else {
        setIDs = course.nineHoleSets.prefix(1).map { $0.id.uuidString }
    }

    let round = Round(
        course: course,
        tee: tee,
        totalScore: score,
        roundType: roundType,
        playedNineHoleSetIDs: setIDs
    )
    round.date = date
    round.totalPutts = putts
    round.weatherConditions = weather.map(\.rawValue)
    return round
}

/// Creates a PracticeSession with specified activities and date.
func makePracticeSession(
    date: Date = Date(),
    activities: [PracticeActivity] = [.rangeSession],
    duration: Int? = nil
) -> PracticeSession {
    let session = PracticeSession(activities: activities, duration: duration)
    session.date = date
    return session
}

/// Creates an EarnedAchievement for a given Achievement case.
func makeEarnedAchievement(_ achievement: Achievement) -> EarnedAchievement {
    EarnedAchievement(achievementID: achievement.rawValue, xpAwarded: achievement.xpReward)
}

// MARK: - Date Helpers

/// Returns a date N days ago from now.
func daysAgo(_ days: Int) -> Date {
    Calendar.current.date(byAdding: .day, value: -days, to: Date())!
}

/// Returns a date N weeks ago from now (same weekday).
func weeksAgo(_ weeks: Int) -> Date {
    Calendar.current.date(byAdding: .weekOfYear, value: -weeks, to: Date())!
}

/// Returns a date N months ago from now.
func monthsAgo(_ months: Int) -> Date {
    Calendar.current.date(byAdding: .month, value: -months, to: Date())!
}
