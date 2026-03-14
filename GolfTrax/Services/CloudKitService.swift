import CloudKit
import Foundation

enum CloudKitError: LocalizedError {
    case notSignedIn
    case networkUnavailable
    case recordNotFound
    case quotaExceeded
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .notSignedIn: return "Please sign in to iCloud in Settings."
        case .networkUnavailable: return "No network connection. Try again later."
        case .recordNotFound: return "No user found with that invite code."
        case .quotaExceeded: return "iCloud storage quota exceeded."
        case .unknown(let error): return error.localizedDescription
        }
    }
}

actor CloudKitService {
    static let shared = CloudKitService()

    private let container = CKContainer(identifier: "iCloud.m2c.golftrax")
    private var publicDB: CKDatabase { container.publicCloudDatabase }

    private static let recordType = "PublicProfile"
    private static let cachedCourseRecordType = "CachedCourse"
    private static let apiCallLogRecordType = "APICallLog"

    // MARK: - Account Status

    func isCloudAvailable() async -> Bool {
        do {
            return try await withThrowingTaskGroup(of: Bool.self) { group in
                group.addTask {
                    let status = try await self.container.accountStatus()
                    return status == .available
                }
                group.addTask {
                    try await Task.sleep(for: .seconds(5))
                    return false  // timeout — assume unavailable
                }
                // Return whichever finishes first
                let result = try await group.next() ?? false
                group.cancelAll()
                return result
            }
        } catch {
            return false
        }
    }

    // MARK: - Publish Profile

    /// Create or update the user's public profile. Returns the CKRecord.ID recordName for persistence.
    @discardableResult
    func publishProfile(
        existingRecordName: String?,
        inviteCode: String,
        displayName: String,
        handicapIndex: Double?,
        level: PlayerLevel,
        totalXP: Int,
        totalRounds: Int,
        averageScore: Double?,
        bestScore: Int?,
        currentWeekStreak: Int,
        earnedBadgeCount: Int,
        totalPracticeSessions: Int,
        practiceSessionsThisWeek: Int
    ) async throws -> String {
        let record: CKRecord

        if let existingName = existingRecordName, !existingName.isEmpty {
            // Fetch existing record to update
            let recordID = CKRecord.ID(recordName: existingName)
            do {
                record = try await publicDB.record(for: recordID)
            } catch {
                // Record may have been deleted; create a new one
                record = CKRecord(recordType: Self.recordType)
            }
        } else {
            record = CKRecord(recordType: Self.recordType)
        }

        record["inviteCode"] = inviteCode as CKRecordValue
        record["displayName"] = displayName as CKRecordValue
        record["handicapIndex"] = handicapIndex as CKRecordValue?
        record["levelRawValue"] = level.rawValue as CKRecordValue
        record["totalXP"] = totalXP as CKRecordValue
        record["totalRounds"] = totalRounds as CKRecordValue
        record["averageScore"] = averageScore as CKRecordValue?
        record["bestScore"] = bestScore as CKRecordValue?
        record["currentWeekStreak"] = currentWeekStreak as CKRecordValue
        record["earnedBadgeCount"] = earnedBadgeCount as CKRecordValue
        record["totalPracticeSessions"] = totalPracticeSessions as CKRecordValue
        record["practiceSessionsThisWeek"] = practiceSessionsThisWeek as CKRecordValue
        record["lastUpdated"] = Date() as CKRecordValue

        let savedRecord = try await publicDB.save(record)
        return savedRecord.recordID.recordName
    }

    // MARK: - Fetch by Invite Code

    /// Search for a user's public profile by invite code. Returns nil if not found.
    func fetchProfile(byInviteCode code: String) async throws -> CKRecord? {
        let predicate = NSPredicate(format: "inviteCode == %@", code.uppercased())
        let query = CKQuery(recordType: Self.recordType, predicate: predicate)

        let (results, _) = try await publicDB.records(matching: query, resultsLimit: 1)

        for (_, result) in results {
            switch result {
            case .success(let record):
                return record
            case .failure:
                continue
            }
        }
        return nil
    }

    // MARK: - Batch Fetch Friends

    /// Fetch multiple friends' profiles by their CKRecord.ID recordNames.
    func fetchProfiles(recordNames: [String]) async throws -> [CKRecord] {
        guard !recordNames.isEmpty else { return [] }

        let recordIDs = recordNames.map { CKRecord.ID(recordName: $0) }
        let results = try await publicDB.records(for: recordIDs)

        var records: [CKRecord] = []
        for (_, result) in results {
            if case .success(let record) = result {
                records.append(record)
            }
        }
        return records
    }

    // MARK: - Delete Profile

    func deleteProfile(recordName: String) async throws {
        let recordID = CKRecord.ID(recordName: recordName)
        try await publicDB.deleteRecord(withID: recordID)
    }

    // MARK: - Course Cache

    /// Search for cached courses by name in CloudKit public database.
    func searchCachedCourses(query: String) async throws -> [CKRecord] {
        let lowered = query.lowercased()
        let predicate = NSPredicate(format: "searchName BEGINSWITH %@", lowered)
        let queryObj = CKQuery(recordType: Self.cachedCourseRecordType, predicate: predicate)

        let (results, _) = try await publicDB.records(matching: queryObj, resultsLimit: 20)

        var records: [CKRecord] = []
        for (_, result) in results {
            if case .success(let record) = result {
                records.append(record)
            }
        }
        return records
    }

    /// Check if a course is already cached by its external API ID.
    func fetchCachedCourse(byExternalID externalID: String) async throws -> CKRecord? {
        let predicate = NSPredicate(format: "externalID == %@", externalID)
        let queryObj = CKQuery(recordType: Self.cachedCourseRecordType, predicate: predicate)

        let (results, _) = try await publicDB.records(matching: queryObj, resultsLimit: 1)

        for (_, result) in results {
            if case .success(let record) = result {
                return record
            }
        }
        return nil
    }

    /// Cache an imported course in CloudKit for future users.
    func cacheCourse(from result: CourseSearchResult) async {
        // Skip if already cached
        if let _ = try? await fetchCachedCourse(byExternalID: result.id) {
            return
        }

        let record = CKRecord(recordType: Self.cachedCourseRecordType)
        record["externalID"] = result.id as CKRecordValue
        record["courseName"] = result.name as CKRecordValue
        record["searchName"] = result.name.lowercased() as CKRecordValue
        record["city"] = result.city as CKRecordValue
        record["state"] = result.state as CKRecordValue
        record["country"] = result.country as CKRecordValue
        record["holes"] = result.holes as CKRecordValue
        record["teeBoxesJSON"] = result.rawTeesJSON as CKRecordValue
        record["cachedAt"] = Date() as CKRecordValue

        do {
            try await publicDB.save(record)
        } catch {
            print("Cache write failed for \(result.name): \(error.localizedDescription)")
        }
    }

    // MARK: - API Call Logging

    /// Increment today's API call counter in CloudKit (one record per day).
    /// Uses a deterministic record ID (e.g. "apilog-2026-03-12") so no query/index needed.
    func logAPICall() async {
        let today = Self.todayDateString()
        let recordID = CKRecord.ID(recordName: "apilog-\(today)")

        // Try to fetch existing record for today
        let record: CKRecord
        do {
            record = try await publicDB.record(for: recordID)
            let current = (record["callCount"] as? NSNumber)?.intValue ?? 0
            record["callCount"] = NSNumber(value: current + 1)
        } catch {
            // No record for today yet — create one
            record = CKRecord(recordType: Self.apiCallLogRecordType, recordID: recordID)
            record["date"] = today as CKRecordValue
            record["callCount"] = NSNumber(value: 1)
        }

        do {
            try await publicDB.save(record)
        } catch {
            print("API call log save failed: \(error.localizedDescription)")
        }
    }

    /// Returns today's date as "yyyy-MM-dd" for use as the daily log key.
    private static func todayDateString() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = .current
        return formatter.string(from: Date())
    }

    // MARK: - Helpers

    /// Map CKError to CloudKitError for cleaner UI handling.
    static func mapError(_ error: Error) -> CloudKitError {
        if let ckError = error as? CKError {
            switch ckError.code {
            case .notAuthenticated:
                return .notSignedIn
            case .networkFailure, .networkUnavailable:
                return .networkUnavailable
            case .quotaExceeded:
                return .quotaExceeded
            default:
                return .unknown(error)
            }
        }
        return .unknown(error)
    }
}

// MARK: - CKRecord Parsing Helper

extension CKRecord {
    nonisolated func string(for key: String) -> String {
        self[key] as? String ?? ""
    }

    nonisolated func optionalDouble(for key: String) -> Double? {
        self[key] as? Double
    }

    nonisolated func optionalInt(for key: String) -> Int? {
        self[key] as? Int
    }

    nonisolated func integer(for key: String) -> Int {
        self[key] as? Int ?? 0
    }

    nonisolated func date(for key: String) -> Date? {
        self[key] as? Date
    }
}

// MARK: - Profile Publisher

struct ProfilePublisher {
    /// Publish the current user's profile to CloudKit. Fire-and-forget safe.
    @MainActor
    static func publish(
        profile: UserProfile,
        rounds: [Round],
        practiceSessions: [PracticeSession],
        achievements: [EarnedAchievement]
    ) async {
        guard !profile.name.isEmpty else { return }

        profile.ensureInviteCode()

        let service = CloudKitService.shared
        guard await service.isCloudAvailable() else { return }

        do {
            let recordName = try await service.publishProfile(
                existingRecordName: profile.cloudRecordName.isEmpty ? nil : profile.cloudRecordName,
                inviteCode: profile.inviteCode,
                displayName: profile.name,
                handicapIndex: GamificationService.handicapIndex(from: rounds),
                level: profile.level,
                totalXP: profile.totalXP,
                totalRounds: rounds.count,
                averageScore: GamificationService.averageScore18(rounds: rounds),
                bestScore: GamificationService.bestScore18(rounds: rounds),
                currentWeekStreak: GamificationService.currentWeekStreak(rounds: rounds),
                earnedBadgeCount: achievements.count,
                totalPracticeSessions: practiceSessions.count,
                practiceSessionsThisWeek: practiceThisWeek(practiceSessions)
            )

            if profile.cloudRecordName.isEmpty || profile.cloudRecordName != recordName {
                profile.cloudRecordName = recordName
            }
        } catch {
            print("CloudKit publish failed: \(error.localizedDescription)")
        }
    }

    private static func practiceThisWeek(_ sessions: [PracticeSession]) -> Int {
        let calendar = Calendar.current
        guard let weekStart = calendar.dateInterval(of: .weekOfYear, for: Date())?.start else {
            return 0
        }
        return sessions.filter { $0.date >= weekStart }.count
    }
}
