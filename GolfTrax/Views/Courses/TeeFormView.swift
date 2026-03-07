import SwiftUI
import SwiftData

struct TeeFormView: View {
    @Environment(\.dismiss) private var dismiss

    let course: Course
    let tee: Tee?

    @State private var name: String = ""
    @State private var selectedColor: String = "#FFFFFF"
    @State private var courseRating: String = ""
    @State private var slopeRating: String = ""
    @State private var yardages: [UUID: Int] = [:]

    private var isEditing: Bool { tee != nil }

    private let teeColors: [(String, String)] = [
        ("Red", "#FF0000"),
        ("White", "#FFFFFF"),
        ("Blue", "#0000FF"),
        ("Gold", "#FFD700"),
        ("Black", "#000000"),
        ("Green", "#008000"),
        ("Silver", "#C0C0C0"),
    ]

    private var totalYardage: Int {
        yardages.values.reduce(0, +)
    }

    init(course: Course, tee: Tee? = nil) {
        self.course = course
        self.tee = tee
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Tee Info") {
                    TextField("Tee Name", text: $name)

                    Picker("Color", selection: $selectedColor) {
                        ForEach(teeColors, id: \.1) { colorName, hex in
                            HStack {
                                Circle()
                                    .fill(Color(hex: hex))
                                    .frame(width: 14, height: 14)
                                    .overlay(
                                        Circle()
                                            .strokeBorder(.secondary.opacity(0.3), lineWidth: 0.5)
                                    )
                                Text(colorName)
                            }
                            .tag(hex)
                        }
                    }
                }

                Section("Yardage by Nine") {
                    ForEach(course.sortedNineHoleSets) { set in
                        let label = set.name.isEmpty ? "Nine \(set.sortOrder + 1)" : set.name
                        Stepper(
                            "\(label): \(yardages[set.id, default: 3000]) yds",
                            value: Binding(
                                get: { yardages[set.id, default: 3000] },
                                set: { yardages[set.id] = $0 }
                            ),
                            in: 250...4500,
                            step: 25
                        )
                    }

                    if course.setCount > 1 {
                        LabeledContent("Total Yardage", value: "\(totalYardage)")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Ratings (Optional)") {
                    TextField("Course Rating", text: $courseRating)
                        .keyboardType(.decimalPad)
                    TextField("Slope Rating", text: $slopeRating)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle(isEditing ? "Edit Tee" : "Add Tee")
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
                if let tee {
                    name = tee.name
                    selectedColor = tee.color
                    if let cr = tee.courseRating { courseRating = String(cr) }
                    if let sr = tee.slopeRating { slopeRating = String(sr) }
                    for ty in tee.teeYardages {
                        if let setID = ty.nineHoleSet?.id {
                            yardages[setID] = ty.yardage
                        }
                    }
                }
                for set in course.sortedNineHoleSets {
                    if yardages[set.id] == nil {
                        yardages[set.id] = 3000
                    }
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        if let tee {
            tee.name = trimmedName
            tee.color = selectedColor
            tee.courseRating = Double(courseRating)
            tee.slopeRating = Int(slopeRating)
            for set in course.sortedNineHoleSets {
                let yardage = yardages[set.id] ?? 3000
                if let existing = tee.teeYardages.first(where: { $0.nineHoleSet?.id == set.id }) {
                    existing.yardage = yardage
                } else {
                    let ty = TeeYardage(yardage: yardage)
                    ty.tee = tee
                    ty.nineHoleSet = set
                    tee.teeYardages.append(ty)
                }
            }
        } else {
            let newTee = Tee(
                name: trimmedName,
                color: selectedColor,
                courseRating: Double(courseRating),
                slopeRating: Int(slopeRating)
            )
            newTee.course = course
            for set in course.sortedNineHoleSets {
                let ty = TeeYardage(yardage: yardages[set.id] ?? 3000)
                ty.tee = newTee
                ty.nineHoleSet = set
                newTee.teeYardages.append(ty)
            }
            course.tees.append(newTee)
        }
        dismiss()
    }
}
