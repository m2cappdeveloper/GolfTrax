import SwiftUI

struct RoundRowView: View {
    let round: Round

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(round.course?.name ?? "Unknown Course")
                    .font(.headline)

                HStack(spacing: 8) {
                    Text(round.date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(round.roundType.displayName)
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
