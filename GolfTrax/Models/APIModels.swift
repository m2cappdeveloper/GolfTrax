import Foundation

// MARK: - API Response (matches actual GolfCourseAPI.com v1 format)

struct APICourseSearchResponse: Decodable, Sendable {
    let courses: [APICourse]
    let metadata: APIMetadata?

    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        courses = try container.decode([APICourse].self, forKey: .courses)
        metadata = try container.decodeIfPresent(APIMetadata.self, forKey: .metadata)
    }

    private enum CodingKeys: String, CodingKey {
        case courses, metadata
    }
}

struct APIMetadata: Decodable, Sendable {
    let currentPage: Int?
    let pageSize: Int?
    let totalRecords: Int?

    enum CodingKeys: String, CodingKey {
        case currentPage = "current_page"
        case pageSize = "page_size"
        case totalRecords = "total_records"
    }
}

struct APICourse: Decodable, Sendable {
    let id: Int
    let clubName: String?
    let courseName: String
    let location: APILocation
    let tees: APITees

    enum CodingKeys: String, CodingKey {
        case id
        case clubName = "club_name"
        case courseName = "course_name"
        case location
        case tees
    }
}

struct APILocation: Decodable, Sendable {
    let address: String?
    let city: String?
    let state: String?
    let country: String?
    let latitude: Double?
    let longitude: Double?
}

struct APITees: Decodable, Sendable {
    let male: [APITeeBox]?
    let female: [APITeeBox]?

    /// All tees combined (male + female), deduplicated by name.
    nonisolated var all: [APITeeBox] {
        var combined: [APITeeBox] = []
        if let male { combined.append(contentsOf: male) }
        if let female { combined.append(contentsOf: female) }
        return combined
    }

    nonisolated var isEmpty: Bool {
        (male?.isEmpty ?? true) && (female?.isEmpty ?? true)
    }
}

// MARK: - Tee Box (actual API format)

struct APITeeBox: Codable, Sendable {
    let teeName: String?
    let courseRating: Double?
    let slopeRating: Int?
    let bogeyRating: Double?
    let totalYards: Int?
    let totalMeters: Int?
    let numberOfHoles: Int?
    let parTotal: Int?
    let frontCourseRating: Double?
    let frontSlopeRating: Int?
    let frontBogeyRating: Double?
    let backCourseRating: Double?
    let backSlopeRating: Int?
    let backBogeyRating: Double?
    let holes: [APIHole]?

    enum CodingKeys: String, CodingKey {
        case teeName = "tee_name"
        case courseRating = "course_rating"
        case slopeRating = "slope_rating"
        case bogeyRating = "bogey_rating"
        case totalYards = "total_yards"
        case totalMeters = "total_meters"
        case numberOfHoles = "number_of_holes"
        case parTotal = "par_total"
        case frontCourseRating = "front_course_rating"
        case frontSlopeRating = "front_slope_rating"
        case frontBogeyRating = "front_bogey_rating"
        case backCourseRating = "back_course_rating"
        case backSlopeRating = "back_slope_rating"
        case backBogeyRating = "back_bogey_rating"
        case holes
    }

    /// Front 9 total yardage from hole-by-hole data.
    nonisolated var frontYardage: Int {
        guard let holes, holes.count >= 9 else { return 0 }
        return holes.prefix(9).reduce(0) { $0 + ($1.yardage ?? 0) }
    }

    /// Back 9 total yardage from hole-by-hole data.
    nonisolated var backYardage: Int {
        guard let holes, holes.count >= 18 else { return 0 }
        return holes.dropFirst(9).prefix(9).reduce(0) { $0 + ($1.yardage ?? 0) }
    }

    /// Front 9 par from hole-by-hole data.
    nonisolated var frontPar: Int {
        guard let holes, holes.count >= 9 else { return parTotal.map { $0 / 2 } ?? 36 }
        return holes.prefix(9).reduce(0) { $0 + ($1.par ?? 0) }
    }

    /// Back 9 par from hole-by-hole data.
    nonisolated var backPar: Int {
        guard let holes, holes.count >= 18 else { return parTotal.map { $0 / 2 } ?? 36 }
        return holes.dropFirst(9).prefix(9).reduce(0) { $0 + ($1.par ?? 0) }
    }
}

struct APIHole: Codable, Sendable {
    let par: Int?
    let yardage: Int?
    let handicap: Int?
}

// MARK: - Course Search Result (UI Display Model)

struct CourseSearchResult: Identifiable, Sendable {
    enum Source: Sendable { case local, cached, api }

    let id: String
    let name: String
    let city: String
    let state: String
    let country: String
    let holes: Int
    let teeBoxes: [APITeeBox]
    let source: Source
    // Raw JSON for CloudKit caching
    let rawTeesJSON: String

    /// Front 9 par from the first tee box with hole data.
    var frontPar: Int {
        teeBoxes.first?.frontPar ?? 36
    }

    /// Back 9 par from the first tee box with hole data.
    var backPar: Int {
        teeBoxes.first?.backPar ?? 36
    }
}

// MARK: - Tee Color Mapping

enum TeeColorMapper: Sendable {
    nonisolated static func hexColor(for teeName: String) -> String {
        switch teeName.lowercased().trimmingCharacters(in: .whitespaces) {
        case "red", "reds":             return "#FF0000"
        case "white", "whites":         return "#FFFFFF"
        case "blue", "blues":           return "#0000FF"
        case "gold", "golds":           return "#FFD700"
        case "yellow", "yellows":       return "#FFD700"
        case "black", "blacks":         return "#000000"
        case "green", "greens":         return "#008000"
        case "silver", "silvers":       return "#C0C0C0"
        case "bronze":                  return "#CD7F32"
        case "purple", "purples":       return "#800080"
        case "orange":                  return "#FF8C00"
        default:                        return "#808080"
        }
    }
}
