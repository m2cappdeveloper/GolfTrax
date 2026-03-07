import SwiftUI
import SwiftData

struct CourseFormView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let course: Course?

    @State private var name: String = ""
    @State private var city: String = ""
    @State private var state: String = ""
    @State private var country: String = ""
    @State private var isSimulatorCourse: Bool = false
    @State private var isEighteenHoles: Bool = true
    @State private var frontNinePar: Int = 36
    @State private var backNinePar: Int = 36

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

                    if !isEditing {
                        Picker("Holes", selection: $isEighteenHoles) {
                            Text("9 Holes").tag(false)
                            Text("18 Holes").tag(true)
                        }
                        .pickerStyle(.segmented)
                    } else {
                        LabeledContent("Holes", value: "\(course?.numberOfHoles ?? 0)")
                    }
                }

                Section("Par") {
                    if isEditing {
                        // Show existing nines with current par
                        ForEach(course?.sortedNineHoleSets ?? []) { set in
                            LabeledContent(
                                set.name.isEmpty ? "Par" : "\(set.name) 9 Par",
                                value: "\(set.par)"
                            )
                        }
                        LabeledContent("Total Par", value: "\(course?.totalPar ?? 0)")
                    } else {
                        Stepper("Front 9 Par: \(frontNinePar)", value: $frontNinePar, in: 27...45)
                        if isEighteenHoles {
                            Stepper("Back 9 Par: \(backNinePar)", value: $backNinePar, in: 27...45)
                            LabeledContent("Total Par", value: "\(frontNinePar + backNinePar)")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Section("Location") {
                    TextField("City", text: $city)
                    TextField("State / Province", text: $state)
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
                    isSimulatorCourse = course.isSimulatorCourse
                    isEighteenHoles = course.setCount == 2
                    let sorted = course.sortedNineHoleSets
                    if let front = sorted.first { frontNinePar = front.par }
                    if sorted.count > 1 { backNinePar = sorted[1].par }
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
            course.isSimulatorCourse = isSimulatorCourse
        } else {
            let newCourse = Course(
                name: trimmedName,
                city: city,
                state: state,
                country: country,
                isSimulatorCourse: isSimulatorCourse
            )
            modelContext.insert(newCourse)

            let front = NineHoleSet(name: "Front", sortOrder: 0, par: frontNinePar)
            front.course = newCourse
            newCourse.nineHoleSets.append(front)

            if isEighteenHoles {
                let back = NineHoleSet(name: "Back", sortOrder: 1, par: backNinePar)
                back.course = newCourse
                newCourse.nineHoleSets.append(back)
            }
        }
        dismiss()
    }
}
