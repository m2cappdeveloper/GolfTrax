import SwiftUI
import SwiftData

struct PracticeFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var date = Date()
    @State private var selectedActivities: Set<PracticeActivity> = []
    @State private var trackDuration: Bool = false
    @State private var duration: Int = 30
    @State private var notes: String = ""

    private var canSave: Bool {
        !selectedActivities.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Date") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section("Activities") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], spacing: 10) {
                        ForEach(PracticeActivity.allCases) { activity in
                            activityButton(activity)
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Duration") {
                    Toggle("Track Duration", isOn: $trackDuration)
                    if trackDuration {
                        Stepper("\(duration) min", value: $duration, in: 5...300, step: 5)
                    }
                }

                Section("Notes") {
                    TextField("Add notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Log Practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
        }
    }

    @ViewBuilder
    private func activityButton(_ activity: PracticeActivity) -> some View {
        let isSelected = selectedActivities.contains(activity)
        Button {
            if isSelected {
                selectedActivities.remove(activity)
            } else {
                selectedActivities.insert(activity)
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: activity.symbol)
                    .font(.title3)
                Text(activity.displayName)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }

    private func save() {
        let session = PracticeSession(
            activities: Array(selectedActivities),
            duration: trackDuration ? duration : nil
        )
        session.date = date
        session.notes = notes

        modelContext.insert(session)
        try? modelContext.save()

        // Gamification: award XP and check achievements
        var allSessions = (try? modelContext.fetch(FetchDescriptor<PracticeSession>())) ?? []
        if !allSessions.contains(where: { $0.id == session.id }) {
            allSessions.append(session)
        }
        let allRounds = (try? modelContext.fetch(FetchDescriptor<Round>())) ?? []
        let allAchievements = (try? modelContext.fetch(FetchDescriptor<EarnedAchievement>())) ?? []

        let result = GamificationService.processPracticeSave(
            session: session,
            allRounds: allRounds,
            allPracticeSessions: allSessions,
            earnedAchievements: allAchievements
        )

        // Get or create profile
        let profiles = (try? modelContext.fetch(FetchDescriptor<UserProfile>())) ?? []
        let profile = profiles.first ?? {
            let p = UserProfile()
            modelContext.insert(p)
            return p
        }()

        // Award session XP
        profile.totalXP += result.sessionXP

        // Award achievement badges
        for badge in result.newAchievements {
            let earned = EarnedAchievement(achievementID: badge.rawValue, xpAwarded: badge.xpReward)
            modelContext.insert(earned)
            profile.totalXP += badge.xpReward
        }

        // Publish updated profile to CloudKit (fire-and-forget)
        let updatedAchievements = (try? modelContext.fetch(FetchDescriptor<EarnedAchievement>())) ?? []
        let profileToPublish = profile
        let roundsToPublish = allRounds
        let sessionsToPublish = allSessions
        let achievementsToPublish = updatedAchievements
        Task {
            await ProfilePublisher.publish(
                profile: profileToPublish,
                rounds: roundsToPublish,
                practiceSessions: sessionsToPublish,
                achievements: achievementsToPublish
            )
        }

        dismiss()
    }
}
