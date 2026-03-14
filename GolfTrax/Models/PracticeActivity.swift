import Foundation

enum PracticeActivity: String, Codable, CaseIterable, Identifiable {
    case swingTraining
    case rangeSession
    case chipping
    case putting

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .swingTraining: return "Swing Training"
        case .rangeSession: return "Range Session"
        case .chipping: return "Chipping"
        case .putting: return "Putting"
        }
    }

    var symbol: String {
        switch self {
        case .swingTraining: return "figure.golf"
        case .rangeSession: return "scope"
        case .chipping: return "arrow.up.right"
        case .putting: return "target"
        }
    }
}
