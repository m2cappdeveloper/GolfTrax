import SwiftUI
import SwiftData

struct PracticeDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let session: PracticeSession

    @State private var showDeleteConfirmation = false

    var body: some View {
        List {
            Section("Activities") {
                ForEach(session.practiceActivities) { activity in
                    HStack(spacing: 10) {
                        Image(systemName: activity.symbol)
                            .font(.title3)
                            .foregroundStyle(Color.accentColor)
                            .frame(width: 30)
                        Text(activity.displayName)
                            .font(.body)
                    }
                }
            }

            Section("Details") {
                LabeledContent("Date") {
                    Text(session.date, style: .date)
                }
                if let duration = session.duration {
                    LabeledContent("Duration", value: "\(duration) min")
                }
            }

            if !session.notes.isEmpty {
                Section("Notes") {
                    Text(session.notes)
                }
            }
        }
        .navigationTitle("Practice Details")
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button("Delete", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }
        }
        .confirmationDialog("Delete Practice Session", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                modelContext.delete(session)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this practice session?")
        }
    }
}
