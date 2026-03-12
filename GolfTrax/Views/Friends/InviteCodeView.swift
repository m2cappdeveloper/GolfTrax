import SwiftUI

struct InviteCodeView: View {
    let code: String
    var compact: Bool = false

    @State private var copied = false

    var body: some View {
        VStack(spacing: compact ? 8 : 16) {
            Text(code.isEmpty ? "------" : code)
                .font(.system(compact ? .title3 : .largeTitle, design: .monospaced))
                .fontWeight(.bold)
                .kerning(compact ? 4 : 8)

            HStack(spacing: 16) {
                Button {
                    UIPasteboard.general.string = code
                    copied = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        copied = false
                    }
                } label: {
                    Label(copied ? "Copied!" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                        .font(.subheadline)
                }
                .disabled(code.isEmpty)

                ShareLink(item: "Add me on GolfTrax! My invite code: \(code)") {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(.subheadline)
                }
                .disabled(code.isEmpty)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, compact ? 8 : 16)
    }
}
