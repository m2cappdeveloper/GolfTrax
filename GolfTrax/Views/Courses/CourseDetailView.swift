import SwiftUI
import SwiftData

struct CourseDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let course: Course

    @State private var showEditCourse = false
    @State private var showAddTee = false
    @State private var showLogRound = false
    @State private var selectedNineHoleSet: NineHoleSet?

    var body: some View {
        List {
            Section("Info") {
                let count = course.setCount
                LabeledContent("Holes") {
                    Text("\(course.numberOfHoles) (\(count) \(count == 1 ? "nine" : "nines"))")
                }
                LabeledContent("Par", value: "\(course.totalPar)")
                if !course.location.isEmpty {
                    LabeledContent("Location", value: course.location)
                }
                if course.isSimulatorCourse {
                    Label("Simulator Course", systemImage: "desktopcomputer")
                }
            }

            Section("Nine-Hole Sets") {
                ForEach(course.sortedNineHoleSets) { set in
                    Button {
                        selectedNineHoleSet = set
                    } label: {
                        HStack {
                            Text(nineHoleSetLabel(set))
                            Spacer()
                            Text("Par \(set.par)")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tint(.primary)
                }
            }

            Section {
                if course.tees.isEmpty {
                    Text("No tees added yet")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(course.tees.sorted(by: { $0.totalYardage < $1.totalYardage })) { tee in
                        NavigationLink {
                            TeeFormView(course: course, tee: tee)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    TeeColorIndicator(hexColor: tee.color)
                                    Text(tee.name)
                                    Spacer()
                                    Text("\(tee.totalYardage) yds")
                                        .foregroundStyle(.secondary)
                                }
                                if course.setCount > 1 {
                                    HStack(spacing: 12) {
                                        ForEach(course.sortedNineHoleSets) { set in
                                            let label = nineHoleSetLabel(set)
                                            let yds = tee.yardage(for: set) ?? 0
                                            Text("\(label): \(yds)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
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

            if !course.tees.isEmpty {
                Section {
                    Button {
                        showLogRound = true
                    } label: {
                        Label("Log Round", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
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
        .sheet(isPresented: $showLogRound) {
            RoundFormView(course: course)
        }
        .sheet(item: $selectedNineHoleSet) { set in
            NineHoleSetFormView(
                nineHoleSet: set,
                allowNameEdit: course.setCount >= 3
            )
        }
    }

    private var recentRounds: [Round] {
        course.rounds.sorted { $0.date > $1.date }
    }

    private func nineHoleSetLabel(_ set: NineHoleSet) -> String {
        set.name.isEmpty ? "Nine \(set.sortOrder + 1)" : set.name
    }

    private func deleteTees(at offsets: IndexSet) {
        let sorted = course.tees.sorted { $0.totalYardage < $1.totalYardage }
        for index in offsets {
            let tee = sorted[index]
            modelContext.delete(tee)
        }
    }
}
