import SwiftUI
import SwiftData
import CloudKit

struct AddFriendView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    @Query private var friends: [Friend]

    @State private var inviteCode = ""
    @State private var isSearching = false
    @State private var foundProfile: FoundProfileData?
    @State private var errorMessage: String?

    private var profile: UserProfile? { profiles.first }

    // TODO: Restore self-friend check after testing
    private var isOwnCode: Bool {
        return false
//        guard let profile else { return false }
//        return inviteCode.uppercased() == profile.inviteCode.uppercased()
    }

    private var isAlreadyFriend: Bool {
        friends.contains { $0.inviteCode.uppercased() == inviteCode.uppercased() }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Enter Friend's Invite Code") {
                    TextField("Invite Code", text: $inviteCode)
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .font(.system(.title2, design: .monospaced))
                        .multilineTextAlignment(.center)
                        .onChange(of: inviteCode) {
                            inviteCode = String(inviteCode.uppercased()
                                .filter { $0.isLetter || $0.isNumber }
                                .prefix(6))
                            foundProfile = nil
                            errorMessage = nil
                        }

                    Button {
                        Task { await search() }
                    } label: {
                        HStack {
                            Spacer()
                            if isSearching {
                                ProgressView()
                                    .padding(.trailing, 8)
                            }
                            Text(isSearching ? "Searching..." : "Search")
                            Spacer()
                        }
                    }
                    .disabled(inviteCode.count != 6 || isSearching || isOwnCode)
                }

                if isOwnCode {
                    Section {
                        Label("That's your own invite code!", systemImage: "person.fill.questionmark")
                            .foregroundStyle(.orange)
                    }
                }

                if isAlreadyFriend && !isOwnCode {
                    Section {
                        Label("You've already added this friend.", systemImage: "checkmark.circle")
                            .foregroundStyle(.green)
                    }
                }

                if let found = foundProfile {
                    Section("Found") {
                        LabeledContent("Name", value: found.displayName)
                        HStack {
                            Text("Level")
                            Spacer()
                            LevelBadgeView(level: found.level, size: 16)
                        }
                        if let hcp = found.handicapIndex {
                            LabeledContent("Handicap", value: String(format: "%.1f", hcp))
                        }
                        LabeledContent("Total Rounds", value: "\(found.totalRounds)")
                        LabeledContent("Practice Sessions", value: "\(found.totalPracticeSessions ?? 0)")
                        LabeledContent("Badges Earned", value: "\(found.earnedBadgeCount)")

                        Button("Add Friend") {
                            addFriend(from: found)
                        }
                        .disabled(isAlreadyFriend)
                    }
                }

                if let error = errorMessage {
                    Section {
                        Label(error, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Add Friend")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func search() async {
        isSearching = true
        errorMessage = nil
        foundProfile = nil

        do {
            let record = try await CloudKitService.shared.fetchProfile(byInviteCode: inviteCode)

            if let record {
                foundProfile = FoundProfileData(
                    recordName: record.recordID.recordName,
                    inviteCode: record.string(for: "inviteCode"),
                    displayName: record.string(for: "displayName"),
                    handicapIndex: record.optionalDouble(for: "handicapIndex"),
                    level: PlayerLevel(rawValue: record.string(for: "levelRawValue")) ?? .bronze,
                    totalXP: record.integer(for: "totalXP"),
                    totalRounds: record.integer(for: "totalRounds"),
                    averageScore: record.optionalDouble(for: "averageScore"),
                    bestScore: record.optionalInt(for: "bestScore"),
                    currentWeekStreak: record.integer(for: "currentWeekStreak"),
                    earnedBadgeCount: record.integer(for: "earnedBadgeCount"),
                    totalPracticeSessions: record.integer(for: "totalPracticeSessions"),
                    practiceSessionsThisWeek: record.integer(for: "practiceSessionsThisWeek"),
                    profileLastUpdated: record.date(for: "lastUpdated")
                )
            } else {
                errorMessage = "No user found with code \(inviteCode)."
            }
        } catch {
            errorMessage = CloudKitService.mapError(error).localizedDescription
        }

        isSearching = false
    }

    private func addFriend(from data: FoundProfileData) {
        let friend = Friend(
            cloudRecordName: data.recordName,
            inviteCode: data.inviteCode,
            displayName: data.displayName,
            handicapIndex: data.handicapIndex,
            levelRawValue: data.level.rawValue,
            totalXP: data.totalXP,
            totalRounds: data.totalRounds,
            averageScore: data.averageScore,
            bestScore: data.bestScore,
            currentWeekStreak: data.currentWeekStreak,
            earnedBadgeCount: data.earnedBadgeCount,
            totalPracticeSessions: data.totalPracticeSessions,
            practiceSessionsThisWeek: data.practiceSessionsThisWeek,
            profileLastUpdated: data.profileLastUpdated
        )
        modelContext.insert(friend)
        dismiss()
    }
}

struct FoundProfileData {
    let recordName: String
    let inviteCode: String
    let displayName: String
    let handicapIndex: Double?
    let level: PlayerLevel
    let totalXP: Int
    let totalRounds: Int
    let averageScore: Double?
    let bestScore: Int?
    let currentWeekStreak: Int
    let earnedBadgeCount: Int
    let totalPracticeSessions: Int?
    let practiceSessionsThisWeek: Int?
    let profileLastUpdated: Date?
}
