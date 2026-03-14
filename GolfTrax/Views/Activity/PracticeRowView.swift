import SwiftUI

struct PracticeRowView: View {
    let session: PracticeSession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    ForEach(session.practiceActivities) { activity in
                        Image(systemName: activity.symbol)
                            .font(.caption)
                            .foregroundStyle(Color.accentColor)
                    }
                    Text(activityNames)
                        .font(.headline)
                        .lineLimit(1)
                }

                HStack(spacing: 8) {
                    Text(session.date, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("Practice")
                        .font(.caption2)
                        .fontWeight(.medium)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.15))
                        .foregroundStyle(.green)
                        .clipShape(Capsule())

                    if let duration = session.duration {
                        Text("\(duration) min")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private var activityNames: String {
        session.practiceActivities.map(\.displayName).joined(separator: ", ")
    }
}
