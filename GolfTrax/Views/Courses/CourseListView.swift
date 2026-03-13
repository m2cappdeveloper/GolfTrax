import SwiftUI
import SwiftData

struct CourseListView: View {
    @Query(sort: \Course.name) private var courses: [Course]
    @State private var searchText = ""
    @State private var showAddCourse = false
    @State private var showCourseSearch = false

    private var filteredCourses: [Course] {
        if searchText.isEmpty { return courses }
        return courses.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if courses.isEmpty {
                    ContentUnavailableView(
                        "No Courses",
                        systemImage: "map",
                        description: Text("Add a course to get started.")
                    )
                } else {
                    List {
                        ForEach(filteredCourses) { course in
                            NavigationLink {
                                CourseDetailView(course: course)
                            } label: {
                                CourseRowView(course: course)
                            }
                        }
                    }
                    .searchable(text: $searchText, prompt: "Search courses")
                }
            }
            .navigationTitle("Courses")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            showCourseSearch = true
                        } label: {
                            Label("Search Online", systemImage: "magnifyingglass")
                        }
                        Button {
                            showAddCourse = true
                        } label: {
                            Label("Add Manually", systemImage: "square.and.pencil")
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddCourse) {
                CourseFormView()
            }
            .sheet(isPresented: $showCourseSearch) {
                CourseSearchView()
            }
        }
    }
}
