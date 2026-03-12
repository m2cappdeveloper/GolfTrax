import SwiftUI
import SwiftData

struct ProfileSetupView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let existingProfile: UserProfile?

    @State private var name: String = ""

    private var isEditing: Bool { existingProfile != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section("Your Name") {
                    TextField("Enter your name", text: $name)
                        .textContentType(.name)
                        .autocorrectionDisabled()
                }

                if isEditing {
                    Section {
                        if let profile = existingProfile {
                            LabeledContent("Level", value: profile.level.displayName)
                            LabeledContent("Total XP", value: "\(profile.totalXP)")
                            LabeledContent("Member Since") {
                                Text(profile.createdAt, style: .date)
                            }
                        }
                    }

                    if let profile = existingProfile, !profile.inviteCode.isEmpty {
                        Section("Invite Code") {
                            InviteCodeView(code: profile.inviteCode, compact: true)
                        }
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Profile" : "Set Up Profile")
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
                if let existingProfile {
                    name = existingProfile.name
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        if let existingProfile {
            existingProfile.name = trimmedName
            existingProfile.ensureInviteCode()
        } else {
            let profile = UserProfile(name: trimmedName)
            modelContext.insert(profile)
        }
        dismiss()
    }
}
