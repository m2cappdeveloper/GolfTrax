import SwiftUI

struct CourseRowView: View {
    let course: Course

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(course.name)
                        .font(.headline)

                    if course.isSimulatorCourse {
                        Image(systemName: "desktopcomputer")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if !course.location.isEmpty {
                    Text(course.location)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Text("\(course.numberOfHoles) holes")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}
