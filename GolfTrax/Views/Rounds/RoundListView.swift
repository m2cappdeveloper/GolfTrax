import SwiftUI
import SwiftData

struct RoundListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Round.date, order: .reverse) private var rounds: [Round]
    @State private var showCoursePicker = false
    @State private var selectedCourseForRound: Course?

    var body: some View {
        NavigationStack {
            Group {
                if rounds.isEmpty {
                    ContentUnavailableView(
                        "No Rounds",
                        systemImage: "flag.fill",
                        description: Text("Log your first round to get started.")
                    )
                } else {
                    List {
                        ForEach(rounds) { round in
                            NavigationLink {
                                RoundDetailView(round: round)
                            } label: {
                                RoundRowView(round: round)
                            }
                        }
                        .onDelete(perform: deleteRounds)
                    }
                }
            }
            .navigationTitle("Rounds")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showCoursePicker = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showCoursePicker) {
                CoursePickerView { course in
                    showCoursePicker = false
                    selectedCourseForRound = course
                }
            }
            .sheet(item: $selectedCourseForRound) { course in
                RoundFormView(course: course)
            }
        }
    }

    private func deleteRounds(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(rounds[index])
        }
    }
}
