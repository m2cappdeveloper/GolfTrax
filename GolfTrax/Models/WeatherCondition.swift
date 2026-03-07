import Foundation

enum WeatherCondition: String, Codable, CaseIterable, Identifiable {
    case sunny
    case cloudy
    case rainy
    case windy
    case hot
    case cold

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .sunny: return "sun.max.fill"
        case .cloudy: return "cloud.fill"
        case .rainy: return "cloud.rain.fill"
        case .windy: return "wind"
        case .hot: return "thermometer.sun.fill"
        case .cold: return "thermometer.snowflake"
        }
    }

    var label: String {
        switch self {
        case .sunny: return "Sunny"
        case .cloudy: return "Cloudy"
        case .rainy: return "Rainy"
        case .windy: return "Windy"
        case .hot: return "Hot"
        case .cold: return "Cold"
        }
    }
}
