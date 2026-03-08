import SwiftUI

struct ActivityStatsSection: View {
    let totalRounds: Int
    let roundsThisMonth: Int
    let currentWeekStreak: Int
    let roundsPerMonthAvg: Double?
    let averagePuttsPerHole: Double?

    var body: some View {
        LabeledContent("Total Rounds") {
            Text("\(totalRounds)")
        }

        LabeledContent("Rounds This Month") {
            Text("\(roundsThisMonth)")
        }

        LabeledContent("Week Streak") {
            HStack(spacing: 4) {
                if currentWeekStreak > 0 {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                        .font(.caption)
                }
                Text("\(currentWeekStreak) \(currentWeekStreak == 1 ? "week" : "weeks")")
            }
        }

        if let avg = roundsPerMonthAvg {
            LabeledContent("Avg Rounds / Month") {
                Text(String(format: "%.1f", avg))
            }
        }

        if let puttsPerHole = averagePuttsPerHole {
            LabeledContent("Avg Putts / Hole") {
                Text(String(format: "%.2f", puttsPerHole))
            }
        }
    }
}
