import Foundation

enum RoundType: String, Codable, CaseIterable {
    case front9
    case back9
    case full18

    var displayName: String {
        switch self {
        case .front9: return "Front 9"
        case .back9: return "Back 9"
        case .full18: return "Full 18"
        }
    }

    var holeCount: Int {
        switch self {
        case .front9, .back9: return 9
        case .full18: return 18
        }
    }
}
