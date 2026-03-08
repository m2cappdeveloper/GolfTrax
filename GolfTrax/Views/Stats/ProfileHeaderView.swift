import SwiftUI

struct ProfileHeaderView: View {
    let profile: UserProfile

    var body: some View {
        VStack(spacing: 12) {
            Text(profile.name.isEmpty ? "Golfer" : profile.name)
                .font(.title2)
                .fontWeight(.bold)

            LevelBadgeView(level: profile.level, size: 28)

            VStack(spacing: 4) {
                ProgressView(value: profile.xpProgressInCurrentLevel)
                    .tint(profile.level.color)

                Text(profile.xpForCurrentLevelRange)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}
