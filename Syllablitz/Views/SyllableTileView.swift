import SwiftUI
import UIKit

struct SyllableTileView: View {
    let text: String
    let isSelected: Bool
    let isHinted: Bool
    let action: () -> Void

    @State private var pulse = false

    var body: some View {
        Button(action: action) {
            Text(text.lowercased())
                .font(.system(size: 15, weight: .semibold, design: .default))
                .foregroundColor(isSelected ? .white : (isHinted ? Color(hex: "#78350F") : .primary))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(isSelected ? Color.accentColor : (isHinted ? Color(hex: "#FDE68A") : Color(.secondarySystemBackground)))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(isHinted && !isSelected ? Color(hex: "#FBBF24") : .clear, lineWidth: 4)
                )
        }
        .buttonStyle(.plain)
        .scaleEffect(isSelected ? 0.96 : (isHinted && pulse ? 1.04 : 1.0))
        .animation(.easeOut(duration: 0.15), value: isSelected)
        .animation(
            isHinted ? Animation.easeInOut(duration: 0.5).repeatForever(autoreverses: true) : .default,
            value: pulse
        )
        .onAppear { if isHinted { pulse = true } }
        .onChange(of: isHinted) { _, hinted in pulse = hinted }
    }
}
