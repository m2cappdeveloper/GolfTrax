import SwiftUI
import SwiftData
import CloudKit

struct FriendsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Friend.displayName) private var friends: [Friend]
    @Query private var profiles: [UserProfile]

    @State private var showAddFriend = false
    @State private var isCloudAvailable = true

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            Group {
                if !isCloudAvailable {
                    ContentUnavailableView(
                        "iCloud Required",
                        systemImage: "icloud.slash",
                        description: Text("Sign in to iCloud in Settings to connect with friends.")
                    )
                } else if friends.isEmpty {
                    VStack(spacing: 24) {
                        if let code = profile?.inviteCode, !code.isEmpty {
                            VStack(spacing: 8) {
                                Text("Your Invite Code")
                                    .font(.headline)
                                InviteCodeView(code: code)
                            }
                            .padding()

                            Divider()
                        }

                        ContentUnavailableView(
                            "No Friends Yet",
                            systemImage: "person.2",
                            description: Text("Share your invite code with friends, or tap + to add a friend by their code.")
                        )
                    }
                } else {
                    List {
                        if let code = profile?.inviteCode, !code.isEmpty {
                            Section("Your Invite Code") {
                                InviteCodeView(code: code, compact: true)
                            }
                        }

                        Section("Friends (\(friends.count))") {
                            ForEach(friends) { friend in
                                NavigationLink(destination: FriendDetailView(friend: friend)) {
                                    friendRow(friend)
                                }
                            }
                            .onDelete(perform: deleteFriends)
                        }
                    }
                    .refreshable {
                        await refreshAllFriends()
                    }
                }
            }
            .navigationTitle("Friends")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showAddFriend = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .disabled(!isCloudAvailable)
                }
            }
            .sheet(isPresented: $showAddFriend) {
                AddFriendView()
            }
            .task {
                await checkCloudAvailability()
                await refreshAllFriends()
            }
        }
    }

    @ViewBuilder
    private func friendRow(_ friend: Friend) -> some View {
        HStack {
            if friend.hasNewActivity {
                Circle()
                    .fill(.blue)
                    .frame(width: 8, height: 8)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(friend.displayName)
                    .font(.headline)
                LevelBadgeView(level: friend.level, size: 14)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                if let hcp = friend.handicapIndex {
                    Text(String(format: "%.1f", hcp))
                        .font(.title3)
                        .fontWeight(.semibold)
                } else {
                    Text("--")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                Text("\(friend.totalRounds) rounds")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private func deleteFriends(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(friends[index])
        }
    }

    private func checkCloudAvailability() async {
        isCloudAvailable = await CloudKitService.shared.isCloudAvailable()
    }

    private func refreshAllFriends() async {
        let recordNames = friends.map(\.cloudRecordName).filter { !$0.isEmpty }
        guard !recordNames.isEmpty else { return }

        do {
            let records = try await CloudKitService.shared.fetchProfiles(recordNames: recordNames)

            for record in records {
                let recordName = record.recordID.recordName
                if let friend = friends.first(where: { $0.cloudRecordName == recordName }) {
                    friend.updateFrom(
                        displayName: record.string(for: "displayName"),
                        handicapIndex: record.optionalDouble(for: "handicapIndex"),
                        levelRawValue: record.string(for: "levelRawValue"),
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
                }
            }
        } catch {
            print("Friends refresh failed: \(error.localizedDescription)")
        }
    }
}
