import Foundation

enum RoundType: String, Codable, CaseIterable {
    case nineHoles
    case eighteenHoles

    var displayName: String {
        switch self {
        case .nineHoles: return "9 Holes"
        case .eighteenHoles: return "18 Holes"
        }
    }

    var holeCount: Int {
        switch self {
        case .nineHoles: return 9
        case .eighteenHoles: return 18
        }
    }

    var setCount: Int {
        switch self {
        case .nineHoles: return 1
        case .eighteenHoles: return 2
        }
    }
}
