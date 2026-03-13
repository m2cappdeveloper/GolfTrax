import SwiftUI
import SwiftData

struct CourseSearchDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let result: CourseSearchResult
    var onImport: ((Course) -> Void)?

    @State private var isImporting = false

    private var totalPar: Int { result.frontPar + result.backPar }

    var body: some View {
        NavigationStack {
            List {
                Section("Course Info") {
                    LabeledContent("Name", value: result.name)
                    if !locationText.isEmpty {
                        LabeledContent("Location", value: locationText)
                    }
                    LabeledContent("Holes", value: "\(result.holes)")
                    LabeledContent("Par", value: "\(totalPar)")
                    if result.holes > 9 {
                        LabeledContent("Front 9 Par", value: "\(result.frontPar)")
                        LabeledContent("Back 9 Par", value: "\(result.backPar)")
                    }
                }

                if result.teeBoxes.isEmpty {
                    Section("Tees") {
                        Label(
                            "No tee data available. You can add tees manually after importing.",
                            systemImage: "info.circle"
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }
                } else {
                    Section("Tees (\(result.teeBoxes.count))") {
                        ForEach(result.teeBoxes.indices, id: \.self) { index in
                            let teeBox = result.teeBoxes[index]
                            let teeName = teeBox.teeName ?? "Unknown"

                            HStack(spacing: 10) {
                                Circle()
                                    .fill(Color(hex: TeeColorMapper.hexColor(for: teeName)))
                                    .frame(width: 14, height: 14)
                                    .overlay(
                                        Circle()
                                            .strokeBorder(.secondary.opacity(0.3), lineWidth: 0.5)
                                    )

                                Text(teeName)
                                    .font(.headline)

                                Spacer()

                                VStack(alignment: .trailing, spacing: 2) {
                                    if let totalYards = teeBox.totalYards, totalYards > 0 {
                                        Text("\(totalYards) yds")
                                            .font(.subheadline)
                                    }
                                    HStack(spacing: 8) {
                                        if let slope = teeBox.slopeRating {
                                            Text("Slope: \(slope)")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        if let rating = teeBox.courseRating {
                                            Text("Rating: \(String(format: "%.1f", rating))")
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                Section {
                    Button {
                        importCourse()
                    } label: {
                        HStack {
                            Spacer()
                            if isImporting {
                                ProgressView()
                                    .padding(.trailing, 8)
                            }
                            Text("Import Course")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                    }
                    .disabled(isImporting)
                }
            }
            .navigationTitle("Course Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func importCourse() {
        isImporting = true
        Task { @MainActor in
            let course = CourseSearchService.shared.importCourse(
                from: result,
                into: modelContext
            )
            onImport?(course)
            dismiss()
        }
    }

    private var locationText: String {
        if result.city.isEmpty && result.state.isEmpty {
            return result.country
        }
        if result.city.isEmpty { return result.state }
        if result.state.isEmpty { return result.city }
        return "\(result.city), \(result.state)"
    }
}
