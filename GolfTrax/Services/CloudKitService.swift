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
        earnedBadgeCount: Int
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
    func string(for key: String) -> String {
        self[key] as? String ?? ""
    }

    func optionalDouble(for key: String) -> Double? {
        self[key] as? Double
    }

    func optionalInt(for key: String) -> Int? {
        self[key] as? Int
    }

    func integer(for key: String) -> Int {
        self[key] as? Int ?? 0
    }
}

// MARK: - Profile Publisher

struct ProfilePublisher {
    /// Publish the current user's profile to CloudKit. Fire-and-forget safe.
    @MainActor
    static func publish(
        profile: UserProfile,
        rounds: [Round],
        achievements: [EarnedAchievement]
    ) async {
        guard !profile.name.isEmpty else { return }

        profile.ensureInviteCode()

        let service = CloudKitService.shared
        guard await service.isCloudAvailable() else { return }

        let nonSimRounds = rounds.filter { !$0.isSimulatorRound }

        do {
            let recordName = try await service.publishProfile(
                existingRecordName: profile.cloudRecordName.isEmpty ? nil : profile.cloudRecordName,
                inviteCode: profile.inviteCode,
                displayName: profile.name,
                handicapIndex: GamificationService.handicapIndex(from: nonSimRounds),
                level: profile.level,
                totalXP: profile.totalXP,
                totalRounds: nonSimRounds.count,
                averageScore: GamificationService.averageScore18(rounds: nonSimRounds),
                bestScore: GamificationService.bestScore18(rounds: nonSimRounds),
                currentWeekStreak: GamificationService.currentWeekStreak(rounds: nonSimRounds),
                earnedBadgeCount: achievements.count
            )

            if profile.cloudRecordName.isEmpty || profile.cloudRecordName != recordName {
                profile.cloudRecordName = recordName
            }
        } catch {
            print("CloudKit publish failed: \(error.localizedDescription)")
        }
    }
}
