import Foundation

enum AchievementCategory: String, CaseIterable {
    case milestone
    case performance
    case consistency
    case improvement
    case explorer
    case practice

    var displayName: String {
        switch self {
        case .milestone: return "Milestones"
        case .performance: return "Performance"
        case .consistency: return "Consistency"
        case .improvement: return "Improvement"
        case .explorer: return "Explorer"
        case .practice: return "Practice"
        }
    }
}

enum Achievement: String, CaseIterable, Identifiable {
    // Milestones
    case firstRound
    case tenRounds
    case twentyFiveRounds
    case fiftyRounds
    case hundredRounds

    // Performance
    case underPar
    case evenPar
    case personalBest
    case bogeyBreaker
    case singleDigitHandicap

    // Consistency
    case weekendWarrior
    case monthlyRegular
    case allWeatherGolfer

    // Improvement
    case trendingDown
    case puttMaster

    // Explorer
    case courseCollector5
    case courseCollector10

    // Practice
    case firstPractice
    case dedicatedPractitioner
    case wellRounded

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .firstRound: return "First Round"
        case .tenRounds: return "10 Rounds"
        case .twentyFiveRounds: return "25 Rounds"
        case .fiftyRounds: return "50 Rounds"
        case .hundredRounds: return "100 Rounds"
        case .underPar: return "Under Par"
        case .evenPar: return "Even Steven"
        case .personalBest: return "Personal Best"
        case .bogeyBreaker: return "Bogey Breaker"
        case .singleDigitHandicap: return "Single Digit"
        case .weekendWarrior: return "Weekend Warrior"
        case .monthlyRegular: return "Monthly Regular"
        case .allWeatherGolfer: return "All-Weather Golfer"
        case .trendingDown: return "Trending Down"
        case .puttMaster: return "Putt Master"
        case .courseCollector5: return "Course Explorer"
        case .courseCollector10: return "Course Collector"
        case .firstPractice: return "First Practice"
        case .dedicatedPractitioner: return "Dedicated"
        case .wellRounded: return "Well-Rounded"
        }
    }

    var description: String {
        switch self {
        case .firstRound: return "Log your first round"
        case .tenRounds: return "Log 10 rounds"
        case .twentyFiveRounds: return "Log 25 rounds"
        case .fiftyRounds: return "Log 50 rounds"
        case .hundredRounds: return "Log 100 rounds"
        case .underPar: return "Shoot under par"
        case .evenPar: return "Shoot exactly even par"
        case .personalBest: return "Beat your personal best at a course"
        case .bogeyBreaker: return "Break 90 on 18 holes"
        case .singleDigitHandicap: return "Reach a single-digit handicap"
        case .weekendWarrior: return "Play 4 weekends in a row"
        case .monthlyRegular: return "Play at least once a month for 6 months"
        case .allWeatherGolfer: return "Play in 4 or more different weather conditions"
        case .trendingDown: return "Lower your handicap 3 times in a row"
        case .puttMaster: return "Average under 1.67 putts per hole over 5 rounds"
        case .courseCollector5: return "Play 5 different courses"
        case .courseCollector10: return "Play 10 different courses"
        case .firstPractice: return "Log your first practice session"
        case .dedicatedPractitioner: return "Log 10 practice sessions"
        case .wellRounded: return "Practice all 4 activity types in one session"
        }
    }

    var symbol: String {
        switch self {
        case .firstRound: return "flag.checkered"
        case .tenRounds: return "10.circle.fill"
        case .twentyFiveRounds: return "25.circle.fill"
        case .fiftyRounds: return "50.circle.fill"
        case .hundredRounds: return "star.circle.fill"
        case .underPar: return "arrow.down.circle.fill"
        case .evenPar: return "equal.circle.fill"
        case .personalBest: return "trophy.fill"
        case .bogeyBreaker: return "bolt.circle.fill"
        case .singleDigitHandicap: return "crown.fill"
        case .weekendWarrior: return "calendar.badge.checkmark"
        case .monthlyRegular: return "calendar.circle.fill"
        case .allWeatherGolfer: return "cloud.sun.fill"
        case .trendingDown: return "chart.line.downtrend.xyaxis"
        case .puttMaster: return "target"
        case .courseCollector5: return "map.fill"
        case .courseCollector10: return "globe.americas.fill"
        case .firstPractice: return "figure.strengthtraining.traditional"
        case .dedicatedPractitioner: return "repeat.circle.fill"
        case .wellRounded: return "star.circle.fill"
        }
    }

    var xpReward: Int {
        switch self {
        case .firstRound: return 50
        case .tenRounds: return 100
        case .twentyFiveRounds: return 150
        case .fiftyRounds: return 200
        case .hundredRounds: return 200
        case .underPar: return 200
        case .evenPar: return 100
        case .personalBest: return 100
        case .bogeyBreaker: return 150
        case .singleDigitHandicap: return 200
        case .weekendWarrior: return 100
        case .monthlyRegular: return 150
        case .allWeatherGolfer: return 75
        case .trendingDown: return 150
        case .puttMaster: return 100
        case .courseCollector5: return 75
        case .courseCollector10: return 150
        case .firstPractice: return 50
        case .dedicatedPractitioner: return 100
        case .wellRounded: return 75
        }
    }

    var category: AchievementCategory {
        switch self {
        case .firstRound, .tenRounds, .twentyFiveRounds, .fiftyRounds, .hundredRounds:
            return .milestone
        case .underPar, .evenPar, .personalBest, .bogeyBreaker, .singleDigitHandicap:
            return .performance
        case .weekendWarrior, .monthlyRegular, .allWeatherGolfer:
            return .consistency
        case .trendingDown, .puttMaster:
            return .improvement
        case .courseCollector5, .courseCollector10:
            return .explorer
        case .firstPractice, .dedicatedPractitioner, .wellRounded:
            return .practice
        }
    }
}
