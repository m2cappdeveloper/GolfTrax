import SwiftUI
import SwiftData

struct RoundFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Course.name) private var courses: [Course]

    @State private var selectedCourse: Course?
    @State private var selectedTee: Tee?
    @State private var roundType: RoundType = .full18
    @State private var date = Date()
    @State private var totalScore: Int = 72
    @State private var totalPutts: Int = 36
    @State private var trackPutts: Bool = false
    @State private var mulligans: Int = 0
    @State private var trackMulligans: Bool = false
    @State private var notes: String = ""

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
                                        Text("(\(tee.totalPar) par)")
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

                    Section("Round Details") {
                        Picker("Type", selection: $roundType) {
                            ForEach(RoundType.allCases, id: \.self) { type in
                                Text(type.displayName).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)

                        DatePicker("Date", selection: $date, displayedComponents: .date)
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
                        .disabled(selectedCourse == nil || selectedTee == nil)
                }
            }
            .onChange(of: selectedCourse) {
                selectedTee = nil
                if let tee = selectedCourse?.tees.first {
                    selectedTee = tee
                    totalScore = tee.totalPar
                }
            }
            .onChange(of: selectedTee) {
                if let tee = selectedTee {
                    totalScore = parForCurrentRoundType(tee: tee)
                    totalPutts = roundType == .full18 ? 36 : 18
                }
            }
            .onChange(of: roundType) {
                if let tee = selectedTee {
                    totalScore = parForCurrentRoundType(tee: tee)
                    totalPutts = roundType == .full18 ? 36 : 18
                }
            }
        }
    }

    private func parForCurrentRoundType(tee: Tee) -> Int {
        switch roundType {
        case .front9:
            return tee.front9Par ?? tee.totalPar / 2
        case .back9:
            return tee.back9Par ?? tee.totalPar / 2
        case .full18:
            return tee.totalPar
        }
    }

    private func save() {
        guard let course = selectedCourse, let tee = selectedTee else { return }

        let round = Round(
            course: course,
            tee: tee,
            totalScore: totalScore,
            roundType: roundType,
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
