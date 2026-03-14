import SwiftUI
import SwiftData

struct FriendDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let friend: Friend

    @State private var showRemoveConfirmation = false

    var body: some View {
        List {
            Section {
                VStack(spacing: 12) {
                    Text(friend.displayName)
                        .font(.title2)
                        .fontWeight(.bold)
                    LevelBadgeView(level: friend.level, size: 28)
                    Text("\(friend.totalXP) XP")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }

            Section("Handicap") {
                HandicapSectionView(
                    handicapIndex: friend.handicapIndex,
                    trend: .insufficientData
                )
            }

            Section("Stats") {
                LabeledContent("Total Rounds", value: "\(friend.totalRounds)")

                if let avg = friend.averageScore {
                    LabeledContent("Average Score (18)") {
                        Text(String(format: "%.1f", avg))
                    }
                }

                if let best = friend.bestScore {
                    LabeledContent("Best Score (18)", value: "\(best)")
                }

                LabeledContent("Week Streak") {
                    HStack(spacing: 4) {
                        if friend.currentWeekStreak > 0 {
                            Image(systemName: "flame.fill")
                                .foregroundStyle(.orange)
                                .font(.caption)
                        }
                        Text("\(friend.currentWeekStreak) \(friend.currentWeekStreak == 1 ? "week" : "weeks")")
                    }
                }
            }

            Section("Practice") {
                LabeledContent("Total Sessions", value: "\(friend.totalPracticeSessions ?? 0)")
                LabeledContent("This Week", value: "\(friend.practiceSessionsThisWeek ?? 0)")
            }

            Section("Achievements") {
                LabeledContent("Badges Earned") {
                    Text("\(friend.earnedBadgeCount) / \(Achievement.allCases.count)")
                }
            }

            Section {
                Button("Remove Friend", role: .destructive) {
                    showRemoveConfirmation = true
                }
            }
        }
        .navigationTitle(friend.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            friend.lastViewed = Date()
            await refresh()
        }
        .confirmationDialog("Remove Friend?", isPresented: $showRemoveConfirmation) {
            Button("Remove", role: .destructive) {
                modelContext.delete(friend)
                dismiss()
            }
        } message: {
            Text("Remove \(friend.displayName) from your friends?")
        }
    }

    private func refresh() async {
        do {
            let records = try await CloudKitService.shared.fetchProfiles(recordNames: [friend.cloudRecordName])
            if let record = records.first {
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
        } catch {
            print("Friend refresh failed: \(error.localizedDescription)")
        }
    }
}
