import SwiftUI
import SwiftData

struct RoundFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Course.name) private var courses: [Course]

    @State private var selectedCourse: Course?
    @State private var selectedTee: Tee?
    @State private var playFront: Bool = true
    @State private var playBack: Bool = true
    @State private var date = Date()
    @State private var totalScore: Int = 72
    @State private var totalPutts: Int = 36
    @State private var trackPutts: Bool = false
    @State private var mulligans: Int = 0
    @State private var trackMulligans: Bool = false
    @State private var notes: String = ""

    /// For a 9-hole course there's only one NineHoleSet, but selecting
    /// both front & back means the player went around twice (18 holes).
    private var roundType: RoundType {
        (playFront && playBack) ? .eighteenHoles : .nineHoles
    }

    private var parForRound: Int {
        guard let course = selectedCourse else { return 72 }
        let sorted = course.sortedNineHoleSets
        if course.setCount == 1 {
            // 9-hole course: one nine, doubled if playing both
            let ninePar = sorted.first?.par ?? 36
            return (playFront && playBack) ? ninePar * 2 : ninePar
        } else {
            // 18-hole course: sum selected nines
            var par = 0
            if playFront, let front = sorted.first { par += front.par }
            if playBack, sorted.count > 1 { par += sorted[1].par }
            return par
        }
    }

    private var selectedSetIDs: [String] {
        guard let course = selectedCourse else { return [] }
        let sorted = course.sortedNineHoleSets
        if course.setCount == 1 {
            guard let only = sorted.first else { return [] }
            // Both selected = played the nine twice, but we still reference the same set
            if playFront || playBack { return [only.id.uuidString] }
            return []
        } else {
            var ids: [String] = []
            if playFront, let front = sorted.first { ids.append(front.id.uuidString) }
            if playBack, sorted.count > 1 { ids.append(sorted[1].id.uuidString) }
            return ids
        }
    }

    private var canSave: Bool {
        selectedCourse != nil
            && selectedTee != nil
            && (playFront || playBack)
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
                                ForEach(course.tees.sorted(by: { $0.totalYardage < $1.totalYardage })) { tee in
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

                    if selectedCourse != nil {
                        Section("Nines Played") {
                            HStack(spacing: 12) {
                                nineToggleButton(label: "Front 9", isOn: $playFront)
                                nineToggleButton(label: "Back 9", isOn: $playBack)
                            }
                            .padding(.vertical, 4)

                            LabeledContent("Playing") {
                                Text(roundType.displayName)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        Section("Round Details") {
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
                playFront = true
                playBack = true
                guard let course = selectedCourse else { return }

                if course.setCount == 1 {
                    // 9-hole course: default to just front (one loop)
                    playBack = false
                }

                if let tee = course.tees.sorted(by: { $0.totalYardage < $1.totalYardage }).first {
                    selectedTee = tee
                }
                totalScore = parForRound
                totalPutts = roundType.setCount * 18
            }
            .onChange(of: playFront) { updateScoreDefaults() }
            .onChange(of: playBack) { updateScoreDefaults() }
        }
    }

    @ViewBuilder
    private func nineToggleButton(label: String, isOn: Binding<Bool>) -> some View {
        Button {
            isOn.wrappedValue.toggle()
        } label: {
            Text(label)
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(isOn.wrappedValue ? Color.accentColor : Color(.systemGray5))
                .foregroundStyle(isOn.wrappedValue ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }

    private func updateScoreDefaults() {
        totalScore = parForRound
        totalPutts = roundType.setCount * 18
    }

    private func save() {
        guard let course = selectedCourse, let tee = selectedTee else { return }
        guard playFront || playBack else { return }

        let round = Round(
            course: course,
            tee: tee,
            totalScore: totalScore,
            roundType: roundType,
            playedNineHoleSetIDs: selectedSetIDs,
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
