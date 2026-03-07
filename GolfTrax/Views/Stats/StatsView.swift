import SwiftUI
import SwiftData

struct StatsView: View {
    @Query private var rounds: [Round]

    private var full18Rounds: [Round] {
        rounds.filter { $0.roundType == .eighteenHoles }
    }

    private var totalRoundsPlayed: Int {
        rounds.count
    }

    private var averageScore: Double? {
        let scores = full18Rounds.map(\.totalScore)
        guard !scores.isEmpty else { return nil }
        return Double(scores.reduce(0, +)) / Double(scores.count)
    }

    private var bestScore: Int? {
        full18Rounds.map(\.totalScore).min()
    }

    private var averagePutts: Double? {
        let putts = rounds.compactMap(\.totalPutts)
        guard !putts.isEmpty else { return nil }
        return Double(putts.reduce(0, +)) / Double(putts.count)
    }

    var body: some View {
        NavigationStack {
            Group {
                if rounds.isEmpty {
                    ContentUnavailableView(
                        "No Stats Yet",
                        systemImage: "chart.bar",
                        description: Text("Log some rounds to see your stats.")
                    )
                } else {
                    List {
                        Section("Overview") {
                            LabeledContent("Total Rounds", value: "\(totalRoundsPlayed)")
                        }

                        Section("Full 18 Scores") {
                            if let avg = averageScore {
                                LabeledContent("Average Score", value: String(format: "%.1f", avg))
                            }
                            if let best = bestScore {
                                LabeledContent("Best Score", value: "\(best)")
                            }
                            if full18Rounds.isEmpty {
                                Text("No full 18-hole rounds yet")
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Section("Putting") {
                            if let avg = averagePutts {
                                LabeledContent("Average Putts", value: String(format: "%.1f", avg))
                            } else {
                                Text("No putt data recorded")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Stats")
        }
    }
}
