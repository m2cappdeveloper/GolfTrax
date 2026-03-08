import SwiftUI

struct AchievementsSectionView: View {
    let earnedAchievements: [EarnedAchievement]

    private var earnedIDs: Set<String> {
        Set(earnedAchievements.map(\.achievementID))
    }

    private var earnedCount: Int {
        earnedIDs.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(earnedCount) / \(Achievement.allCases.count) Unlocked")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 12) {
                ForEach(Achievement.allCases) { achievement in
                    achievementIcon(achievement)
                }
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func achievementIcon(_ achievement: Achievement) -> some View {
        let isEarned = earnedIDs.contains(achievement.rawValue)
        let earned = earnedAchievements.first { $0.achievementID == achievement.rawValue }

        VStack(spacing: 4) {
            Image(systemName: achievement.symbol)
                .font(.title2)
                .foregroundStyle(isEarned ? Color.accentColor : Color(.systemGray4))

            Text(achievement.displayName)
                .font(.caption2)
                .foregroundStyle(isEarned ? .primary : .secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            if let earned {
                Text(earned.dateEarned, style: .date)
                    .font(.system(size: 8))
                    .foregroundStyle(.tertiary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 70)
        .padding(.vertical, 4)
        .background(isEarned ? Color.accentColor.opacity(0.08) : Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(isEarned ? Color.accentColor.opacity(0.3) : .clear, lineWidth: 1)
        )
        .help(isEarned ? achievement.displayName : achievement.description)
    }
}
