import SwiftUI
import SwiftData

struct RoundFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Course.name) private var courses: [Course]

    @State private var selectedCourse: Course?
    @State private var selectedTee: Tee?
    @State private var roundType: RoundType = .eighteenHoles
    @State private var selectedSetIDs: Set<UUID> = []
    @State private var date = Date()
    @State private var totalScore: Int = 72
    @State private var totalPutts: Int = 36
    @State private var trackPutts: Bool = false
    @State private var mulligans: Int = 0
    @State private var trackMulligans: Bool = false
    @State private var notes: String = ""

    private var availableRoundTypes: [RoundType] {
        guard let course = selectedCourse else { return [.eighteenHoles] }
        if course.setCount == 1 { return [.nineHoles] }
        return [.nineHoles, .eighteenHoles]
    }

    private var parForSelectedSets: Int {
        guard let course = selectedCourse else { return 72 }
        return course.nineHoleSets
            .filter { selectedSetIDs.contains($0.id) }
            .reduce(0) { $0 + $1.par }
    }

    private var canSave: Bool {
        selectedCourse != nil
            && selectedTee != nil
            && !selectedSetIDs.isEmpty
            && selectedSetIDs.count == roundType.setCount
    }

    var body: some View {
        NavigationStack {
            Form {
                if courses.isEmpty {
                    Section {
                        ContentUnavailableView(
                            "No Courses",
                            systemImage: "map",
                            description: Text("Add a course first before logging a round.")
                        )
                    }
                } else {
                    Section("Course") {
                        Picker("Course", selection: $selectedCourse) {
                            Text("Select a course").tag(nil as Course?)
                            ForEach(courses) { course in
                                Text(course.name).tag(course as Course?)
                            }
                        }

                        if let course = selectedCourse, !course.tees.isEmpty {
                            Picker("Tee", selection: $selectedTee) {
                                Text("Select a tee").tag(nil as Tee?)
                                ForEach(course.tees.sorted(by: { $0.totalYardage > $1.totalYardage })) { tee in
                                    HStack {
                                        Text(tee.name)
                                        Text("(\(tee.totalYardage) yds)")
                                            .foregroundStyle(.secondary)
                                    }
                                    .tag(tee as Tee?)
                                }
                            }
                        } else if selectedCourse != nil {
                            Text("No tees — add tees to this course first")
                                .foregroundStyle(.secondary)
                        }
                    }

                    if let course = selectedCourse {
                        Section("Round Details") {
                            if availableRoundTypes.count > 1 {
                                Picker("Type", selection: $roundType) {
                                    ForEach(availableRoundTypes, id: \.self) { type in
                                        Text(type.displayName).tag(type)
                                    }
                                }
                                .pickerStyle(.segmented)
                            } else {
                                LabeledContent("Type", value: roundType.displayName)
                            }

                            // For 18-hole courses playing 9, let them pick front or back
                            if course.setCount == 2 && roundType == .nineHoles {
                                Picker("Which Nine?", selection: Binding(
                                    get: { selectedSetIDs.first },
                                    set: { if let id = $0 { selectedSetIDs = [id] } }
                                )) {
                                    ForEach(course.sortedNineHoleSets) { set in
                                        Text("\(set.name) 9 (Par \(set.par))").tag(set.id as UUID?)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }

                            DatePicker("Date", selection: $date, displayedComponents: .date)
                        }
                    }

                    Section("Score") {
                        Stepper("Score: \(totalScore)", value: $totalScore, in: 1...200)

                        Toggle("Track Putts", isOn: $trackPutts)
                        if trackPutts {
                            Stepper("Putts: \(totalPutts)", value: $totalPutts, in: 0...100)
                        }

                        Toggle("Track Mulligans", isOn: $trackMulligans)
                        if trackMulligans {
                            Stepper("Mulligans: \(mulligans)", value: $mulligans, in: 0...50)
                        }
                    }

                    Section("Notes") {
                        TextField("Add notes...", text: $notes, axis: .vertical)
                            .lineLimit(3...6)
                    }
                }
            }
            .navigationTitle("Log Round")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(!canSave)
                }
            }
            .onChange(of: selectedCourse) {
                selectedTee = nil
                selectedSetIDs = []
                guard let course = selectedCourse else { return }

                if course.setCount == 1 {
                    roundType = .nineHoles
                    selectedSetIDs = Set(course.nineHoleSets.map(\.id))
                } else {
                    roundType = .eighteenHoles
                    selectedSetIDs = Set(course.nineHoleSets.map(\.id))
                }

                if let tee = course.tees.sorted(by: { $0.totalYardage > $1.totalYardage }).first {
                    selectedTee = tee
                }
                totalScore = parForSelectedSets
                totalPutts = roundType.setCount * 18
            }
            .onChange(of: roundType) {
                guard let course = selectedCourse else { return }
                if roundType == .nineHoles {
                    if let first = course.sortedNineHoleSets.first {
                        selectedSetIDs = [first.id]
                    }
                } else {
                    selectedSetIDs = Set(course.nineHoleSets.map(\.id))
                }
                totalScore = parForSelectedSets
                totalPutts = roundType.setCount * 18
            }
        }
    }

    private func save() {
        guard let course = selectedCourse, let tee = selectedTee else { return }
        guard !selectedSetIDs.isEmpty else { return }

        let round = Round(
            course: course,
            tee: tee,
            totalScore: totalScore,
            roundType: roundType,
            playedNineHoleSetIDs: selectedSetIDs.map(\.uuidString),
            isSimulatorRound: course.isSimulatorCourse
        )
        round.date = date
        round.totalPutts = trackPutts ? totalPutts : nil
        round.mulligans = trackMulligans ? mulligans : nil
        round.notes = notes

        modelContext.insert(round)
        dismiss()
    }
}
