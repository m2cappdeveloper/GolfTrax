import CloudKit
import Foundation
import SwiftData

actor CourseSearchService {
    static let shared = CourseSearchService()

    private let apiService = GolfCourseAPIService.shared
    private let cloudService = CloudKitService.shared

    // MARK: - Search (3-Tier)

    /// Search for courses: CloudKit cache first, then API fallback.
    func search(query: String) async throws -> [CourseSearchResult] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 3 else { return [] }

        var results: [CourseSearchResult] = []
        var foundExternalIDs: Set<String> = []

        // Tier 1: CloudKit cache
        do {
            let cloudAvailable = await cloudService.isCloudAvailable()
            if cloudAvailable {
                let cachedRecords = try await cloudService.searchCachedCourses(query: trimmed)
                for record in cachedRecords {
                    let result = Self.courseSearchResult(from: record, source: .cached, apiService: apiService)
                    if !foundExternalIDs.contains(result.id) {
                        results.append(result)
                        foundExternalIDs.insert(result.id)
                    }
                }
            }
        } catch {
            // CloudKit failed — continue to API
            print("CloudKit cache search failed: \(error.localizedDescription)")
        }

        // Tier 2: API (only if CloudKit returned nothing)
        if results.isEmpty {
            let apiCourses = try await apiService.searchCourses(query: trimmed)

            for apiCourse in apiCourses {
                let externalID = String(apiCourse.id)
                guard !foundExternalIDs.contains(externalID) else { continue }

                let allTees = apiCourse.tees.all
                let numberOfHoles = allTees.first?.numberOfHoles ?? 18

                let result = CourseSearchResult(
                    id: externalID,
                    name: apiCourse.courseName,
                    city: apiCourse.location.city ?? "",
                    state: apiCourse.location.state ?? "",
                    country: apiCourse.location.country ?? "",
                    holes: numberOfHoles,
                    teeBoxes: allTees,
                    source: .api,
                    rawTeesJSON: apiService.encodeTeeBoxes(allTees)
                )
                results.append(result)
                foundExternalIDs.insert(externalID)
            }

            // Cache API results in CloudKit (fire-and-forget)
            if !apiCourses.isEmpty {
                Task {
                    await cloudService.cacheCourseBatch(apiCourses)
                }
            }

            // Log API call for usage tracking (fire-and-forget)
            Task {
                await cloudService.logAPICall()
            }
        }

        return results
    }

    // MARK: - Import Course to SwiftData

    /// Create a full Course object graph from a search result.
    nonisolated func importCourse(from result: CourseSearchResult, into modelContext: ModelContext) -> Course {
        let course = Course(
            name: result.name,
            city: result.city,
            state: result.state,
            country: result.country,
            isUserCreated: false
        )
        course.externalID = result.id
        modelContext.insert(course)

        // Determine par from first tee with hole data
        let referenceTee = result.teeBoxes.first
        let isNineHole = result.holes <= 9

        let frontPar = referenceTee?.frontPar ?? 36
        let backPar = referenceTee?.backPar ?? 36

        // Create NineHoleSets
        let front = NineHoleSet(name: "Front", sortOrder: 0, par: frontPar)
        front.course = course
        course.nineHoleSets.append(front)

        var back: NineHoleSet?
        if !isNineHole {
            let backNine = NineHoleSet(name: "Back", sortOrder: 1, par: backPar)
            backNine.course = course
            course.nineHoleSets.append(backNine)
            back = backNine
        }

        // Deduplicate tees by name (male/female may have same tee name)
        var seenTeeNames: Set<String> = []

        for teeBox in result.teeBoxes {
            let teeName = teeBox.teeName ?? "Unknown"
            guard !seenTeeNames.contains(teeName) else { continue }
            seenTeeNames.insert(teeName)

            let tee = Tee(
                name: teeName,
                color: TeeColorMapper.hexColor(for: teeName)
            )
            tee.course = course
            course.tees.append(tee)

            // Front 9 TeeYardage
            let frontTY = TeeYardage(
                yardage: teeBox.frontYardage,
                courseRating: teeBox.frontCourseRating,
                slopeRating: teeBox.frontSlopeRating
            )
            frontTY.tee = tee
            frontTY.nineHoleSet = front
            tee.teeYardages.append(frontTY)

            // Back 9 TeeYardage (18-hole courses)
            if let back {
                let backTY = TeeYardage(
                    yardage: teeBox.backYardage,
                    courseRating: teeBox.backCourseRating,
                    slopeRating: teeBox.backSlopeRating
                )
                backTY.tee = tee
                backTY.nineHoleSet = back
                tee.teeYardages.append(backTY)
            }
        }

        return course
    }

    // MARK: - Helpers

    /// Convert a CloudKit CachedCourse record to a CourseSearchResult.
    private nonisolated static func courseSearchResult(
        from record: CKRecord,
        source: CourseSearchResult.Source,
        apiService: GolfCourseAPIService
    ) -> CourseSearchResult {
        let teesJSON = record.string(for: "teeBoxesJSON")
        let teeBoxes = apiService.parseTeeBoxes(from: teesJSON)
        let numberOfHoles = teeBoxes.first?.numberOfHoles ?? 18

        return CourseSearchResult(
            id: record.string(for: "externalID"),
            name: record.string(for: "courseName"),
            city: record.string(for: "city"),
            state: record.string(for: "state"),
            country: record.string(for: "country"),
            holes: numberOfHoles,
            teeBoxes: teeBoxes,
            source: source,
            rawTeesJSON: teesJSON
        )
    }
}
