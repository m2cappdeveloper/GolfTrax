import SwiftUI

struct TeeColorIndicator: View {
    let hexColor: String

    var body: some View {
        Circle()
            .fill(Color(hex: hexColor))
            .frame(width: 14, height: 14)
            .overlay(
                Circle()
                    .strokeBorder(.secondary.opacity(0.3), lineWidth: 0.5)
            )
    }
}
