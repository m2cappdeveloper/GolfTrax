import SwiftUI

struct ScoringStatsSection: View {
    let averageScore: Double?
    let bestScore: Int?
    let recentScores: [Int]

    var body: some View {
        if let avg = averageScore {
            LabeledContent("Average Score (18)") {
                Text(String(format: "%.1f", avg))
            }
        }

        if let best = bestScore {
            LabeledContent("Best Score (18)") {
                Text("\(best)")
            }
        }

        if !recentScores.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("Recent Scores")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    ForEach(Array(recentScores.enumerated()), id: \.offset) { _, score in
                        Text("\(score)")
                            .font(.caption)
                            .fontWeight(.medium)
                            .frame(minWidth: 28)
                            .padding(.vertical, 4)
                            .padding(.horizontal, 4)
                            .background(Color(.systemGray6))
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                    }
                }
            }
            .padding(.vertical, 4)
        }

        if averageScore == nil && bestScore == nil {
            Text("No 18-hole rounds yet")
                .foregroundStyle(.secondary)
        }
    }
}
