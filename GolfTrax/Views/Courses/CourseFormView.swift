import SwiftUI
import SwiftData

struct CourseFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let course: Course?

    @State private var name: String = ""
    @State private var city: String = ""
    @State private var state: String = ""
    @State private var country: String = "USA"
    @State private var numberOfHoles: Int = 18
    @State private var isSimulatorCourse: Bool = false

    private var isEditing: Bool { course != nil }

    init(course: Course? = nil) {
        self.course = course
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Course Info") {
                    TextField("Course Name", text: $name)
                    Toggle("Simulator Course", isOn: $isSimulatorCourse)
                    Picker("Holes", selection: $numberOfHoles) {
                        Text("9").tag(9)
                        Text("18").tag(18)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Location") {
                    TextField("City", text: $city)
                    TextField("State", text: $state)
                    TextField("Country", text: $country)
                }
            }
            .navigationTitle(isEditing ? "Edit Course" : "Add Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let course {
                    name = course.name
                    city = course.city
                    state = course.state
                    country = course.country
                    numberOfHoles = course.numberOfHoles
                    isSimulatorCourse = course.isSimulatorCourse
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        if let course {
            course.name = trimmedName
            course.city = city
            course.state = state
            course.country = country
            course.numberOfHoles = numberOfHoles
            course.isSimulatorCourse = isSimulatorCourse
        } else {
            let newCourse = Course(
                name: trimmedName,
                city: city,
                state: state,
                country: country,
                numberOfHoles: numberOfHoles,
                isSimulatorCourse: isSimulatorCourse
            )
            modelContext.insert(newCourse)
        }
        dismiss()
    }
}
