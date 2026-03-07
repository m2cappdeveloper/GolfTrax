import SwiftUI
import SwiftData

struct TeeFormView: View {
    @Environment(\.dismiss) private var dismiss

    let course: Course
    let tee: Tee?

    @State private var name: String = ""
    @State private var selectedColor: String = "#FFFFFF"
    @State private var totalPar: Int = 72
    @State private var totalYardage: Int = 6000
    @State private var courseRating: String = ""
    @State private var slopeRating: String = ""
    @State private var front9Par: String = ""
    @State private var back9Par: String = ""
    @State private var front9Yardage: String = ""
    @State private var back9Yardage: String = ""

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

                Section("Course Details") {
                    Stepper("Par: \(totalPar)", value: $totalPar, in: 27...80)
                    Stepper("Yardage: \(totalYardage)", value: $totalYardage, in: 500...8000, step: 50)
                }

                Section("Ratings (Optional)") {
                    TextField("Course Rating", text: $courseRating)
                        .keyboardType(.decimalPad)
                    TextField("Slope Rating", text: $slopeRating)
                        .keyboardType(.numberPad)
                }

                DisclosureGroup("9-Hole Details (Optional)") {
                    TextField("Front 9 Par", text: $front9Par)
                        .keyboardType(.numberPad)
                    TextField("Back 9 Par", text: $back9Par)
                        .keyboardType(.numberPad)
                    TextField("Front 9 Yardage", text: $front9Yardage)
                        .keyboardType(.numberPad)
                    TextField("Back 9 Yardage", text: $back9Yardage)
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
                    totalPar = tee.totalPar
                    totalYardage = tee.totalYardage
                    if let cr = tee.courseRating { courseRating = String(cr) }
                    if let sr = tee.slopeRating { slopeRating = String(sr) }
                    if let fp = tee.front9Par { front9Par = String(fp) }
                    if let bp = tee.back9Par { back9Par = String(bp) }
                    if let fy = tee.front9Yardage { front9Yardage = String(fy) }
                    if let by = tee.back9Yardage { back9Yardage = String(by) }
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
            tee.totalPar = totalPar
            tee.totalYardage = totalYardage
            tee.courseRating = Double(courseRating)
            tee.slopeRating = Int(slopeRating)
            tee.front9Par = Int(front9Par)
            tee.back9Par = Int(back9Par)
            tee.front9Yardage = Int(front9Yardage)
            tee.back9Yardage = Int(back9Yardage)
        } else {
            let newTee = Tee(
                name: trimmedName,
                color: selectedColor,
                totalPar: totalPar,
                totalYardage: totalYardage,
                courseRating: Double(courseRating),
                slopeRating: Int(slopeRating),
                front9Par: Int(front9Par),
                back9Par: Int(back9Par),
                front9Yardage: Int(front9Yardage),
                back9Yardage: Int(back9Yardage)
            )
            newTee.course = course
            course.tees.append(newTee)
        }
        dismiss()
    }
}
