import SwiftUI
import UIKit

/// The avatar customization screen. Every unlockable — Noggins, Faces,
/// Accessories — is shown at full visual fidelity even when locked, so
/// picking a goal to chase is part of the appeal. What stays hidden is
/// *how* to unlock it: a small lock badge marks locked items, but never
/// names the achievement — that stays a surprise for the Achievements
/// tab to reveal once actually earned.
///
/// Noggin (head shape/color/pattern/ears/mane) and Face (eyes, nose if
/// applicable, mouth) are fully independent — any Face works on any
/// Noggin. Each animal's matching Face unlocks alongside its Noggin
/// (same achievement), but nothing forces them to be worn together.
struct AvatarEditorView: View {
    @Binding var avatar: AvatarConfig
    let unlocked: Set<String>

    private let previewSize: CGFloat = 48
    private let gridColumns = [GridItem(.adaptive(minimum: 68), spacing: 10)]

    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            HStack {
                Spacer()
                AvatarView(config: avatar, size: 140)
                Spacer()
            }

            optionSection(title: "NOGGIN") {
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(AvatarNoggins, id: \.id) { option in
                        previewCard(
                            preview: AvatarConfig(noggin: option.id, face: avatar.face, accessory: avatar.accessory),
                            isSelected: avatar.noggin == option.id,
                            isUnlocked: AvatarUnlock.isUnlocked(requires: option.requires, unlocked: unlocked),
                            onSelect: { avatar.noggin = option.id }
                        )
                    }
                }
            }

            optionSection(title: "FACE") {
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(AvatarFaces, id: \.id) { option in
                        previewCard(
                            preview: AvatarConfig(noggin: avatar.noggin, face: option.id, accessory: avatar.accessory),
                            isSelected: avatar.face == option.id,
                            isUnlocked: AvatarUnlock.isUnlocked(requires: option.requires, unlocked: unlocked),
                            onSelect: { avatar.face = option.id }
                        )
                    }
                }
            }

            optionSection(title: "ACCESSORY") {
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(AvatarAccessories, id: \.id) { option in
                        previewCard(
                            preview: AvatarConfig(noggin: avatar.noggin, face: avatar.face, accessory: option.id),
                            isSelected: avatar.accessory == option.id,
                            isUnlocked: AvatarUnlock.isUnlocked(requires: option.requires, unlocked: unlocked),
                            onSelect: { avatar.accessory = option.id }
                        )
                    }
                }
            }
        }
        .padding(.bottom, 32)
    }

    private func previewCard(
        preview: AvatarConfig, isSelected: Bool, isUnlocked: Bool, onSelect: @escaping () -> Void
    ) -> some View {
        Button(action: { if isUnlocked { onSelect() } }) {
            ZStack(alignment: .bottomTrailing) {
                AvatarView(config: preview, size: previewSize)
                if !isUnlocked {
                    lockBadge(size: 18)
                        .offset(x: 2, y: 2)
                }
            }
            .padding(6)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? Color.black.opacity(0.08) : Color(.secondarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(isSelected ? Color.primary : .clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    /// A generic "locked" indicator — deliberately doesn't say which
    /// achievement unlocks it. That stays a surprise.
    private func lockBadge(size: CGFloat) -> some View {
        Circle()
            .fill(Color.black.opacity(0.65))
            .frame(width: size, height: size)
            .overlay(
                Image(systemName: "lock.fill")
                    .font(.system(size: size * 0.5, weight: .bold))
                    .foregroundColor(.white)
            )
    }

    private func optionSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
            content()
        }
    }
}
