import SwiftUI
import SwiftData

/// Unified list of rounds and practice sessions, sorted by date.
struct ActivityListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Round.date, order: .reverse) private var rounds: [Round]
    @Query(sort: \PracticeSession.date, order: .reverse) private var practiceSessions: [PracticeSession]

    @State private var showCoursePicker = false
    @State private var selectedCourseForRound: Course?
    @State private var showPracticeForm = false

    private var activityItems: [ActivityItem] {
        var items: [ActivityItem] = []
        items.append(contentsOf: rounds.map { .round($0) })
        items.append(contentsOf: practiceSessions.map { .practice($0) })
        return items.sorted { $0.date > $1.date }
    }

    var body: some View {
        NavigationStack {
            Group {
                if activityItems.isEmpty {
                    ContentUnavailableView(
                        "No Activity",
                        systemImage: "figure.golf",
                        description: Text("Log a round or practice session to get started.")
                    )
                } else {
                    List {
                        ForEach(activityItems) { item in
                            switch item {
                            case .round(let round):
                                NavigationLink {
                                    RoundDetailView(round: round)
                                } label: {
                                    RoundRowView(round: round)
                                }
                            case .practice(let session):
                                NavigationLink {
                                    PracticeDetailView(session: session)
                                } label: {
                                    PracticeRowView(session: session)
                                }
                            }
                        }
                        .onDelete(perform: deleteItems)
                    }
                }
            }
            .navigationTitle("Activity")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            showCoursePicker = true
                        } label: {
                            Label("Log Round", systemImage: "flag.fill")
                        }
                        Button {
                            showPracticeForm = true
                        } label: {
                            Label("Log Practice", systemImage: "figure.golf")
                        }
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
            .sheet(isPresented: $showPracticeForm) {
                PracticeFormView()
            }
        }
    }

    private func deleteItems(at offsets: IndexSet) {
        let items = activityItems
        for index in offsets {
            switch items[index] {
            case .round(let round):
                modelContext.delete(round)
            case .practice(let session):
                modelContext.delete(session)
            }
        }
    }
}

// MARK: - Activity Item Wrapper

enum ActivityItem: Identifiable {
    case round(Round)
    case practice(PracticeSession)

    var id: UUID {
        switch self {
        case .round(let round): return round.id
        case .practice(let session): return session.id
        }
    }

    var date: Date {
        switch self {
        case .round(let round): return round.date
        case .practice(let session): return session.date
        }
    }
}
