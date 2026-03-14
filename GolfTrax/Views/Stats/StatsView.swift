import SwiftUI
import SwiftData

struct StatsView: View {
    @Query private var rounds: [Round]
    @Query private var profiles: [UserProfile]
    @Query(sort: \EarnedAchievement.dateEarned, order: .reverse)
    private var achievements: [EarnedAchievement]

    @Environment(\.modelContext) private var modelContext

    @State private var showProfileSetup = false

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        NavigationStack {
            Group {
                if rounds.isEmpty && profile == nil {
                    ContentUnavailableView(
                        "No Stats Yet",
                        systemImage: "chart.bar",
                        description: Text("Log some rounds to see your stats.")
                    )
                } else {
                    List {
                        if let profile {
                            Section {
                                ProfileHeaderView(profile: profile)
                            }
                        }

                        Section("Handicap") {
                            HandicapSectionView(
                                handicapIndex: GamificationService.handicapIndex(from: rounds),
                                trend: GamificationService.handicapTrend(from: rounds)
                            )
                        }

                        Section("Scoring") {
                            ScoringStatsSection(
                                averageScore: GamificationService.averageScore18(rounds: rounds),
                                bestScore: GamificationService.bestScore18(rounds: rounds),
                                recentScores: GamificationService.recentScoreDetails(rounds: rounds, last: 5)
                            )
                        }

                        Section("Activity") {
                            ActivityStatsSection(
                                totalRounds: rounds.count,
                                roundsThisMonth: GamificationService.roundsThisMonth(rounds: rounds),
                                currentWeekStreak: GamificationService.currentWeekStreak(rounds: rounds),
                                roundsPerMonthAvg: GamificationService.averageRoundsPerMonth(rounds: rounds),
                                averagePuttsPerHole: GamificationService.averagePuttsPerHole(rounds: rounds)
                            )
                        }

                        Section("Achievements") {
                            AchievementsSectionView(earnedAchievements: achievements)
                        }
                    }
                }
            }
            .navigationTitle("Stats")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showProfileSetup = true
                    } label: {
                        Image(systemName: "person.circle")
                    }
                }
            }
            .sheet(isPresented: $showProfileSetup) {
                ProfileSetupView(existingProfile: profile)
            }
            .onAppear {
                if profile == nil && !rounds.isEmpty {
                    showProfileSetup = true
                }
            }
        }
    }
}
