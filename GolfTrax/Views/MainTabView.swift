import SwiftData
import SwiftUI

struct MainTabView: View {
    @Query private var profiles: [UserProfile]
    @Query private var rounds: [Round]
    @Query private var achievements: [EarnedAchievement]
    @Query private var practiceSessions: [PracticeSession]

    var body: some View {
        TabView {
            ActivityListView()
                .tabItem {
                    Label("Activity", systemImage: "figure.golf")
                }

            CourseListView()
                .tabItem {
                    Label("Courses", systemImage: "map.fill")
                }

            FriendsListView()
                .tabItem {
                    Label("Friends", systemImage: "person.2.fill")
                }

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
        .task {
            await publishProfileOnLaunch()
        }
    }

    private func publishProfileOnLaunch() async {
        guard let profile = profiles.first, !profile.name.isEmpty else { return }
        await ProfilePublisher.publish(
            profile: profile,
            rounds: rounds,
            practiceSessions: practiceSessions,
            achievements: achievements
        )
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [Course.self, Tee.self, Round.self, NineHoleSet.self, TeeYardage.self, UserProfile.self, EarnedAchievement.self, Friend.self, PracticeSession.self], inMemory: true)
}
