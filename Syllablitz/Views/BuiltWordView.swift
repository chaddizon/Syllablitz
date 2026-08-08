import SwiftUI

/// Shows the syllables the player has tapped so far, growing left to right
/// in large type as each one is added.
struct BuiltWordView: View {
    let syllables: [String]

    var body: some View {
        HStack(spacing: 1) {
            if syllables.isEmpty {
                Text("Tap syllables to build a word")
                    .font(.system(size: 19, weight: .regular))
                    .foregroundColor(.secondary)
            } else {
                ForEach(Array(syllables.enumerated()), id: \.offset) { _, syllable in
                    Text(syllable.lowercased())
                        .font(.system(size: 34, weight: .bold, design: .default))
                        .foregroundColor(.primary)
                        .transition(
                            .asymmetric(
                                insertion: .move(edge: .bottom).combined(with: .opacity),
                                removal: .opacity
                            )
                        )
                }
            }
        }
        .animation(.spring(response: 0.32, dampingFraction: 0.75), value: syllables)
        .frame(minHeight: 46)
        .frame(maxWidth: .infinity, alignment: .center)
        .multilineTextAlignment(.center)
    }
}
