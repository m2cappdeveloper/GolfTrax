import SwiftUI
import SwiftData

struct RoundDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let round: Round

    @State private var showDeleteConfirmation = false

    var body: some View {
        List {
            Section {
                HStack {
                    Spacer()
                    ScoreDisplayView(
                        score: round.totalScore,
                        relativeToPar: round.scoreRelativeToPar
                    )
                    Spacer()
                }
            }

            Section("Details") {
                LabeledContent("Course", value: round.course?.name ?? "Unknown")
                if let tee = round.tee {
                    HStack {
                        Text("Tee")
                        Spacer()
                        TeeColorIndicator(hexColor: tee.color)
                        Text(tee.name)
                            .foregroundStyle(.secondary)
                    }
                }
                LabeledContent("Type", value: round.roundType.displayName)
                if !round.playedNineHoleSets.isEmpty {
                    let names = round.playedNineHoleSets.map {
                        $0.name.isEmpty ? "Nine \($0.sortOrder + 1)" : $0.name
                    }.joined(separator: " + ")
                    LabeledContent("Nines Played", value: names)
                }
                LabeledContent("Date") {
                    Text(round.date, style: .date)
                }
                if round.isSimulatorRound {
                    Label("Simulator Round", systemImage: "desktopcomputer")
                }
            }

            if !round.weather.isEmpty {
                Section("Weather") {
                    HStack(spacing: 16) {
                        ForEach(round.weather) { condition in
                            VStack(spacing: 2) {
                                Image(systemName: condition.symbol)
                                    .font(.title3)
                                Text(condition.label)
                                    .font(.caption2)
                            }
                            .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if round.totalPutts != nil || round.mulligans != nil {
                Section("Stats") {
                    if let putts = round.totalPutts {
                        LabeledContent("Putts", value: "\(putts)")
                    }
                    if let mulligans = round.mulligans {
                        LabeledContent("Mulligans", value: "\(mulligans)")
                    }
                }
            }

            if !round.notes.isEmpty {
                Section("Notes") {
                    Text(round.notes)
                }
            }
        }
        .navigationTitle("Round Details")
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button("Delete", role: .destructive) {
                    showDeleteConfirmation = true
                }
            }
        }
        .confirmationDialog("Delete Round", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                modelContext.delete(round)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this round?")
        }
    }
}
