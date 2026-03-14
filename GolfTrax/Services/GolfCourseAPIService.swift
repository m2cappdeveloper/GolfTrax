import Foundation

enum GolfCourseAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case rateLimited
    case serverError(Int)
    case decodingFailed(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid request."
        case .invalidResponse:
            return "Unexpected response from server."
        case .rateLimited:
            return "Daily search limit reached. Please try again tomorrow."
        case .serverError(let code):
            return "Server error (\(code)). Please try again later."
        case .decodingFailed(let error):
            return "Unable to read course data: \(error.localizedDescription)"
        case .networkError:
            return "No internet connection. Check your network and try again."
        }
    }
}

actor GolfCourseAPIService {
    static let shared = GolfCourseAPIService()

    private let baseURL = "https://api.golfcourseapi.com/v1"
    private let session = URLSession.shared

    // MARK: - Search Courses

    func searchCourses(query: String) async throws -> [APICourse] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return [] }

        guard var components = URLComponents(string: "\(baseURL)/search") else {
            throw GolfCourseAPIError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "search_query", value: trimmed),
        ]

        guard let url = components.url else {
            throw GolfCourseAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue("Key \(APIKeys.golfCourseAPI)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 15

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw GolfCourseAPIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw GolfCourseAPIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200:
            break
        case 429:
            throw GolfCourseAPIError.rateLimited
        case 400...499:
            throw GolfCourseAPIError.serverError(httpResponse.statusCode)
        case 500...599:
            throw GolfCourseAPIError.serverError(httpResponse.statusCode)
        default:
            throw GolfCourseAPIError.invalidResponse
        }

        return try decodeAPICourses(from: data)
    }

    // MARK: - Parse Cached Tees JSON

    /// Parse tees from a cached JSON string (used for CloudKit cache).
    nonisolated func parseTeeBoxes(from jsonString: String?) -> [APITeeBox] {
        guard let jsonString, !jsonString.isEmpty else { return [] }
        guard let data = jsonString.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([APITeeBox].self, from: data)) ?? []
    }

    /// Encode tee boxes to JSON for CloudKit caching.
    nonisolated func encodeTeeBoxes(_ tees: [APITeeBox]) -> String {
        guard let data = try? JSONEncoder().encode(tees) else { return "[]" }
        return String(data: data, encoding: .utf8) ?? "[]"
    }
}

/// Decode API response outside actor isolation to avoid Decodable concurrency warning.
private nonisolated func decodeAPICourses(from data: Data) throws -> [APICourse] {
    do {
        let result = try JSONDecoder().decode(APICourseSearchResponse.self, from: data)
        return result.courses
    } catch {
        throw GolfCourseAPIError.decodingFailed(error)
    }
}
