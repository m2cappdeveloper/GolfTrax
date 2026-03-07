import SwiftUI

struct ScoreDisplayView: View {
    let score: Int
    let relativeToPar: Int?

    var body: some View {
        VStack(spacing: 4) {
            Text("\(score)")
                .font(.title)
                .fontWeight(.bold)

            if let diff = relativeToPar {
                Text(formatDiff(diff))
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(colorForDiff(diff))
            }
        }
    }

    private func formatDiff(_ diff: Int) -> String {
        if diff == 0 { return "E" }
        if diff > 0 { return "+\(diff)" }
        return "\(diff)"
    }

    private func colorForDiff(_ diff: Int) -> Color {
        if diff < 0 { return .green }
        if diff > 0 { return .red }
        return .primary
    }
}
