import SwiftUI
import SwiftData

struct RoundFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let course: Course

    @State private var selectedTee: Tee?
    @State private var playFront: Bool = true
    @State private var playBack: Bool = true
    @State private var date = Date()
    @State private var totalScore: Int = 72
    @State private var totalPutts: Int = 36
    @State private var trackPutts: Bool = false
    @State private var mulligans: Int = 0
    @State private var trackMulligans: Bool = false
    @State private var isSimulatorRound: Bool = false
    @State private var selectedWeather: Set<WeatherCondition> = []
    @State private var notes: String = ""

    private var roundType: RoundType {
        (playFront && playBack) ? .eighteenHoles : .nineHoles
    }

    private var parForRound: Int {
        let sorted = course.sortedNineHoleSets
        if course.setCount == 1 {
            let ninePar = sorted.first?.par ?? 36
            return (playFront && playBack) ? ninePar * 2 : ninePar
        } else {
            var par = 0
            if playFront, let front = sorted.first { par += front.par }
            if playBack, sorted.count > 1 { par += sorted[1].par }
            return par
        }
    }

    private var selectedSetIDs: [String] {
        let sorted = course.sortedNineHoleSets
        if course.setCount == 1 {
            guard let only = sorted.first else { return [] }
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
        selectedTee != nil && (playFront || playBack)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Course") {
                    LabeledContent("Course", value: course.name)

                    if !course.tees.isEmpty {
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
                    } else {
                        Text("No tees — add tees to this course first")
                            .foregroundStyle(.secondary)
                    }
                }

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

                Section("Conditions") {
                    Toggle("Simulator Round", isOn: $isSimulatorRound)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Weather")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 70))], spacing: 10) {
                            ForEach(WeatherCondition.allCases) { condition in
                                weatherButton(condition)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("Notes") {
                    TextField("Add notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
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
            .onAppear {
                if course.setCount == 1 {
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
    private func weatherButton(_ condition: WeatherCondition) -> some View {
        let isSelected = selectedWeather.contains(condition)
        Button {
            if isSelected {
                selectedWeather.remove(condition)
            } else {
                selectedWeather.insert(condition)
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: condition.symbol)
                    .font(.title3)
                Text(condition.label)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor.opacity(0.15) : Color(.systemGray6))
            .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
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
        guard let tee = selectedTee else { return }
        guard playFront || playBack else { return }

        let round = Round(
            course: course,
            tee: tee,
            totalScore: totalScore,
            roundType: roundType,
            playedNineHoleSetIDs: selectedSetIDs,
            isSimulatorRound: isSimulatorRound
        )
        round.date = date
        round.totalPutts = trackPutts ? totalPutts : nil
        round.mulligans = trackMulligans ? mulligans : nil
        round.weatherConditions = selectedWeather.map(\.rawValue)
        round.notes = notes

        modelContext.insert(round)

        // Gamification: award XP and check achievements
        let allRounds = (try? modelContext.fetch(FetchDescriptor<Round>())) ?? []
        let allAchievements = (try? modelContext.fetch(FetchDescriptor<EarnedAchievement>())) ?? []

        let result = GamificationService.processRoundSave(
            round: round,
            allRounds: allRounds,
            earnedAchievements: allAchievements
        )

        // Get or create profile
        let profiles = (try? modelContext.fetch(FetchDescriptor<UserProfile>())) ?? []
        let profile = profiles.first ?? {
            let p = UserProfile()
            modelContext.insert(p)
            return p
        }()

        // Award round XP
        profile.totalXP += result.roundXP

        // Award achievement badges
        for badge in result.newAchievements {
            let earned = EarnedAchievement(achievementID: badge.rawValue, xpAwarded: badge.xpReward)
            modelContext.insert(earned)
            profile.totalXP += badge.xpReward
        }

        // Publish updated profile to CloudKit (fire-and-forget)
        let updatedAchievements = (try? modelContext.fetch(FetchDescriptor<EarnedAchievement>())) ?? []
        let profileToPublish = profile
        let roundsToPublish = allRounds
        let achievementsToPublish = updatedAchievements
        Task {
            await ProfilePublisher.publish(
                profile: profileToPublish,
                rounds: roundsToPublish,
                achievements: achievementsToPublish
            )
        }

        dismiss()
    }
}
