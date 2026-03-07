import SwiftUI
import SwiftData

struct NineHoleSetFormView: View {
    @Environment(\.dismiss) private var dismiss
    let nineHoleSet: NineHoleSet
    let allowNameEdit: Bool

    @State private var name: String = ""
    @State private var par: Int = 36

    var body: some View {
        NavigationStack {
            Form {
                if allowNameEdit {
                    Section("Name") {
                        TextField("Nine Name", text: $name)
                    }
                }
                Section("Par") {
                    Stepper("Par: \(par)", value: $par, in: 27...45)
                }
            }
            .navigationTitle("Edit Nine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
            .onAppear {
                name = nineHoleSet.name
                par = nineHoleSet.par
            }
        }
    }

    private func save() {
        if allowNameEdit {
            nineHoleSet.name = name.trimmingCharacters(in: .whitespaces)
        }
        nineHoleSet.par = par
        dismiss()
    }
}
