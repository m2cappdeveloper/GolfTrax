import SwiftUI

struct LevelBadgeView: View {
    let level: PlayerLevel
    var size: CGFloat = 24

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: level.symbol)
                .font(.system(size: size))
                .foregroundStyle(level.color)
            Text(level.displayName)
                .font(size > 20 ? .headline : .caption)
                .foregroundStyle(level.color)
        }
    }
}
