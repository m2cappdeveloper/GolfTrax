import SwiftUI

struct ScoringStatsSection: View {
    let averageScore: Double?
    let bestScore: Int?
    let recentScores: [RecentScoreData]

    private var trend: ScoreTrend {
        guard recentScores.count >= 2 else { return .neutral }
        let recent = recentScores.suffix(3).compactMap(\.relativeToPar)
        let older = recentScores.prefix(max(recentScores.count - 3, 1)).compactMap(\.relativeToPar)
        guard !recent.isEmpty, !older.isEmpty else { return .neutral }
        let recentAvg = Double(recent.reduce(0, +)) / Double(recent.count)
        let olderAvg = Double(older.reduce(0, +)) / Double(older.count)
        let diff = recentAvg - olderAvg
        if diff <= -1 { return .improving }
        if diff >= 1 { return .worsening }
        return .neutral
    }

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
                HStack(spacing: 6) {
                    Text("Recent Scores")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    trendIndicator
                }
                HStack(spacing: 6) {
                    ForEach(recentScores.reversed()) { data in
                        scorePill(data)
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

    @ViewBuilder
    private var trendIndicator: some View {
        switch trend {
        case .improving:
            HStack(spacing: 2) {
                Image(systemName: "arrow.down.right")
                    .font(.caption2)
                Text("Improving")
                    .font(.caption2)
            }
            .foregroundStyle(.green)
        case .worsening:
            HStack(spacing: 2) {
                Image(systemName: "arrow.up.right")
                    .font(.caption2)
                Text("Rising")
                    .font(.caption2)
            }
            .foregroundStyle(.red)
        case .neutral:
            HStack(spacing: 2) {
                Image(systemName: "arrow.right")
                    .font(.caption2)
                Text("Steady")
                    .font(.caption2)
            }
            .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func scorePill(_ data: RecentScoreData) -> some View {
        VStack(spacing: 2) {
            Text("\(data.score)")
                .font(.caption)
                .fontWeight(.semibold)
            if let diff = data.relativeToPar {
                Text(diff == 0 ? "E" : (diff > 0 ? "+\(diff)" : "\(diff)"))
                    .font(.system(size: 9))
                    .foregroundStyle(pillColor(for: diff))
            }
        }
        .frame(minWidth: 36)
        .padding(.vertical, 4)
        .padding(.horizontal, 4)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private func pillColor(for diff: Int) -> Color {
        if diff < 0 { return .green }
        if diff > 0 { return .red }
        return .primary
    }
}

private enum ScoreTrend {
    case improving, worsening, neutral
}
