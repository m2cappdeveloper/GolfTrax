import SwiftUI
import SwiftData

struct CourseSearchView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var existingCourses: [Course]

    @State private var searchText = ""
    @State private var results: [CourseSearchResult] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    @State private var hasSearched = false
    @State private var selectedResult: CourseSearchResult?
    @State private var importedCourse: Course?

    /// Optional callback when a course is imported (used from CoursePickerView).
    var onImport: ((Course) -> Void)?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Course name (3+ characters)", text: $searchText)
                            .textInputAutocapitalization(.words)
                            .autocorrectionDisabled()
                            .onSubmit { performSearch() }

                        if isSearching {
                            ProgressView()
                        } else {
                            Button {
                                performSearch()
                            } label: {
                                Image(systemName: "magnifyingglass")
                            }
                            .disabled(searchText.trimmingCharacters(in: .whitespaces).count < 3)
                        }
                    }
                }

                if let errorMessage {
                    Section {
                        Label(errorMessage, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.red)
                            .font(.subheadline)
                    }
                }

                if !results.isEmpty {
                    Section("Results (\(results.count))") {
                        ForEach(results) { result in
                            let alreadyAdded = existingCourses.contains {
                                $0.externalID == result.id
                            }
                            Button {
                                if !alreadyAdded {
                                    selectedResult = result
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(result.name)
                                            .font(.headline)
                                        if !result.city.isEmpty || !result.state.isEmpty {
                                            Text(locationText(result))
                                                .font(.subheadline)
                                                .foregroundStyle(.secondary)
                                        }
                                    }

                                    Spacer()

                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("\(result.holes) holes")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        if alreadyAdded {
                                            Text("Added")
                                                .font(.caption2)
                                                .fontWeight(.medium)
                                                .foregroundStyle(.green)
                                        } else if result.source == .cached {
                                            Image(systemName: "icloud.fill")
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                }
                            }
                            .tint(.primary)
                            .disabled(alreadyAdded)
                        }
                    }
                } else if hasSearched && !isSearching {
                    Section {
                        ContentUnavailableView(
                            "No Courses Found",
                            systemImage: "magnifyingglass",
                            description: Text("Try a different search term.")
                        )
                    }
                }
            }
            .navigationTitle("Search Courses")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(item: $selectedResult) { result in
                CourseSearchDetailView(result: result) { course in
                    if let onImport {
                        onImport(course)
                    }
                    dismiss()
                }
            }
        }
    }

    private func performSearch() {
        let trimmed = searchText.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 3 else { return }

        isSearching = true
        errorMessage = nil
        hasSearched = true

        Task {
            do {
                let searchResults = try await CourseSearchService.shared.search(query: trimmed)
                await MainActor.run {
                    results = searchResults
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    results = []
                    isSearching = false
                }
            }
        }
    }

    private func locationText(_ result: CourseSearchResult) -> String {
        if result.city.isEmpty && result.state.isEmpty {
            return result.country
        }
        if result.city.isEmpty { return result.state }
        if result.state.isEmpty { return result.city }
        return "\(result.city), \(result.state)"
    }
}
