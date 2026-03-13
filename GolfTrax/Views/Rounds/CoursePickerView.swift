import SwiftUI
import SwiftData

struct CoursePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Course.name) private var courses: [Course]
    @State private var searchText: String = ""
    @State private var showCourseSearch = false

    let onSelect: (Course) -> Void

    private var filteredCourses: [Course] {
        if searchText.isEmpty { return courses }
        return courses.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if courses.isEmpty {
                    VStack(spacing: 20) {
                        ContentUnavailableView(
                            "No Courses",
                            systemImage: "map",
                            description: Text("Search online or add a course manually.")
                        )
                        Button {
                            showCourseSearch = true
                        } label: {
                            Label("Search Online", systemImage: "magnifyingglass")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(filteredCourses) { course in
                            Button {
                                onSelect(course)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(course.name)
                                            .font(.headline)
                                        if !course.location.isEmpty {
                                            Text(course.location)
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                    }
                                    Spacer()
                                    Text("\(course.numberOfHoles) holes")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .tint(.primary)
                        }

                        Section {
                            Button {
                                showCourseSearch = true
                            } label: {
                                Label("Search Online for Course", systemImage: "magnifyingglass")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Course")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search courses")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(isPresented: $showCourseSearch) {
                CourseSearchView { importedCourse in
                    onSelect(importedCourse)
                }
            }
        }
    }
}
