import SwiftUI
import SwiftData

struct TeeFormView: View {
    @Environment(\.dismiss) private var dismiss

    let course: Course
    let tee: Tee?

    @State private var name: String = ""
    @State private var selectedColor: String = "#FFFFFF"
    @State private var yardageStrings: [UUID: String] = [:]
    @State private var courseRatings: [UUID: String] = [:]
    @State private var slopeRatings: [UUID: String] = [:]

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
        yardageStrings.values.compactMap { Int($0) }.reduce(0, +)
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

                ForEach(course.sortedNineHoleSets) { set in
                    let label = set.name.isEmpty ? "Nine" : "\(set.name) 9"
                    Section(label) {
                        HStack {
                            Text("Yardage")
                            Spacer()
                            TextField("0", text: Binding(
                                get: { yardageStrings[set.id, default: ""] },
                                set: { yardageStrings[set.id] = $0.filter(\.isNumber) }
                            ))
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        }

                        HStack {
                            Text("Course Rating")
                            Spacer()
                            TextField("e.g. 35.2", text: Binding(
                                get: { courseRatings[set.id, default: ""] },
                                set: { courseRatings[set.id] = $0 }
                            ))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        }

                        HStack {
                            Text("Slope Rating")
                            Spacer()
                            TextField("e.g. 125", text: Binding(
                                get: { slopeRatings[set.id, default: ""] },
                                set: { slopeRatings[set.id] = $0.filter(\.isNumber) }
                            ))
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                        }
                    }
                }

                if course.setCount > 1 {
                    Section {
                        LabeledContent("Total Yardage", value: "\(totalYardage)")
                    }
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
                    for ty in tee.teeYardages {
                        if let setID = ty.nineHoleSet?.id {
                            yardageStrings[setID] = String(ty.yardage)
                            if let cr = ty.courseRating { courseRatings[setID] = String(cr) }
                            if let sr = ty.slopeRating { slopeRatings[setID] = String(sr) }
                        }
                    }
                }
                for set in course.sortedNineHoleSets {
                    if yardageStrings[set.id] == nil { yardageStrings[set.id] = "" }
                    if courseRatings[set.id] == nil { courseRatings[set.id] = "" }
                    if slopeRatings[set.id] == nil { slopeRatings[set.id] = "" }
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
            for set in course.sortedNineHoleSets {
                let yardage = Int(yardageStrings[set.id] ?? "") ?? 0
                let cr = Double(courseRatings[set.id] ?? "")
                let sr = Int(slopeRatings[set.id] ?? "")
                if let existing = tee.teeYardages.first(where: { $0.nineHoleSet?.id == set.id }) {
                    existing.yardage = yardage
                    existing.courseRating = cr
                    existing.slopeRating = sr
                } else {
                    let ty = TeeYardage(yardage: yardage, courseRating: cr, slopeRating: sr)
                    ty.tee = tee
                    ty.nineHoleSet = set
                    tee.teeYardages.append(ty)
                }
            }
        } else {
            let newTee = Tee(name: trimmedName, color: selectedColor)
            newTee.course = course
            for set in course.sortedNineHoleSets {
                let yardage = Int(yardageStrings[set.id] ?? "") ?? 0
                let cr = Double(courseRatings[set.id] ?? "")
                let sr = Int(slopeRatings[set.id] ?? "")
                let ty = TeeYardage(yardage: yardage, courseRating: cr, slopeRating: sr)
                ty.tee = newTee
                ty.nineHoleSet = set
                newTee.teeYardages.append(ty)
            }
            course.tees.append(newTee)
        }
        dismiss()
    }
}
