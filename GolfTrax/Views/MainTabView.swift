import SwiftData
import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            RoundListView()
                .tabItem {
                    Label("Rounds", systemImage: "flag.fill")
                }

            CourseListView()
                .tabItem {
                    Label("Courses", systemImage: "map.fill")
                }

            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [Course.self, Tee.self, Round.self, NineHoleSet.self, TeeYardage.self, UserProfile.self, EarnedAchievement.self], inMemory: true)
}
