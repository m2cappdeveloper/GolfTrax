import SwiftUI
import SwiftData

struct CourseDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let course: Course

    @State private var showEditCourse = false
    @State private var showAddTee = false

    var body: some View {
        List {
            Section("Info") {
                LabeledContent("Holes", value: "\(course.numberOfHoles)")
                if !course.location.isEmpty {
                    LabeledContent("Location", value: course.location)
                }
                if course.isSimulatorCourse {
                    Label("Simulator Course", systemImage: "desktopcomputer")
                }
            }

            Section {
                if course.tees.isEmpty {
                    Text("No tees added yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(course.tees.sorted(by: { $0.totalYardage > $1.totalYardage })) { tee in
                        NavigationLink {
                            TeeFormView(course: course, tee: tee)
                        } label: {
                            HStack {
                                TeeColorIndicator(hexColor: tee.color)
                                Text(tee.name)
                                Spacer()
                                Text("\(tee.totalPar) par")
                                    .foregroundStyle(.secondary)
                                Text("·")
                                    .foregroundStyle(.secondary)
                                Text("\(tee.totalYardage) yds")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteTees)
                }
            } header: {
                HStack {
                    Text("Tees")
                    Spacer()
                    Button {
                        showAddTee = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }

            if !recentRounds.isEmpty {
                Section("Recent Rounds") {
                    ForEach(recentRounds.prefix(5)) { round in
                        RoundRowView(round: round)
                    }
                }
            }
        }
        .navigationTitle(course.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEditCourse = true }
            }
        }
        .sheet(isPresented: $showEditCourse) {
            CourseFormView(course: course)
        }
        .sheet(isPresented: $showAddTee) {
            TeeFormView(course: course)
        }
    }

    private var recentRounds: [Round] {
        course.rounds.sorted { $0.date > $1.date }
    }

    private func deleteTees(at offsets: IndexSet) {
        let sorted = course.tees.sorted { $0.totalYardage > $1.totalYardage }
        for index in offsets {
            let tee = sorted[index]
            modelContext.delete(tee)
        }
    }
}
