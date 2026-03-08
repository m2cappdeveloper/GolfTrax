import SwiftUI

struct HandicapSectionView: View {
    let handicapIndex: Double?
    let trend: HandicapTrend

    var body: some View {
        if let hcp = handicapIndex {
            HStack {
                Spacer()
                VStack(spacing: 4) {
                    Text(String(format: "%.1f", hcp))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                    HStack(spacing: 4) {
                        trendIcon
                        Text("Handicap Index")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .padding(.vertical, 8)
        } else {
            HStack {
                Spacer()
                VStack(spacing: 4) {
                    Text("—")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                    Text("Handicap Index")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Log more rounds with course ratings")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                Spacer()
            }
            .padding(.vertical, 8)
        }
    }

    @ViewBuilder
    private var trendIcon: some View {
        switch trend {
        case .improving:
            Image(systemName: "arrow.down.right")
                .font(.caption)
                .foregroundStyle(.green)
        case .worsening:
            Image(systemName: "arrow.up.right")
                .font(.caption)
                .foregroundStyle(.red)
        case .stable:
            Image(systemName: "arrow.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        case .insufficientData:
            EmptyView()
        }
    }
}
