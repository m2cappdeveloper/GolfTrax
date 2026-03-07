import SwiftUI

struct RoundRowView: View {
    let round: Round

    private var roundTypeLabel: String {
        let sets = round.playedNineHoleSets
        if sets.isEmpty { return round.roundType.displayName }
        if sets.count == round.course?.nineHoleSets.count ?? 0 {
            return round.roundType.displayName
        }
        return sets.map { $0.name.isEmpty ? "Nine \($0.sortOrder + 1)" : $0.name }
            .joined(separator: " + ")
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(round.course?.name ?? "Unknown Course")
                    .font(.headline)

                HStack(spacing: 8) {
                    Text(round.date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(roundTypeLabel)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.fill)
                        .clipShape(Capsule())
                }
            }

            Spacer()

            ScoreDisplayView(
                score: round.totalScore,
                relativeToPar: round.scoreRelativeToPar
            )
        }
        .padding(.vertical, 4)
    }
}
