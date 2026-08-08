import SwiftUI
import UIKit
import StoreKit

struct CustomizeView: View {
    @ObservedObject var profile: ProfileStore
    @ObservedObject var purchases: PurchaseManager
    let onBack: () -> Void

    @State private var tab: Tab = .avatar

    enum Tab: String, CaseIterable {
        case avatar = "Avatar"
        case achievements = "Achievements"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button(action: onBack) {
                    Text("Back")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color(.secondarySystemBackground)))
                }
                Spacer()
                if tab == .achievements {
                    Text("\(profile.stats.unlockedAchievements.count)/\(Achievements.all.count) unlocked")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            Picker("Tab", selection: $tab) {
                ForEach(Tab.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 16)

            ScrollView {
                if tab == .avatar {
                    AvatarEditorView(avatar: Binding(
                        get: { profile.avatar },
                        set: { profile.avatar = $0 }
                    ), unlocked: profile.stats.unlockedAchievements)
                    .padding(.horizontal, 20)
                } else {
                    achievementsList
                        .padding(.horizontal, 20)
                }

                if !purchases.hasRemovedAds {
                    Button(action: { Task { await purchases.restorePurchases() } }) {
                        Text("Restore Purchases")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
            }
        }
    }

    private var achievementsList: some View {
        VStack(spacing: 10) {
            ForEach(Achievements.all) { achievement in
                let unlocked = profile.stats.unlockedAchievements.contains(achievement.id)
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(unlocked ? achievement.name : "Locked")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(unlocked ? Color(hex: "#92400E") : .secondary)
                        Spacer()
                        if unlocked { Text("🏆") }
                    }
                    Text(unlocked ? achievement.description : "???")
                        .font(.system(size: 14))
                        .foregroundColor(unlocked ? Color(hex: "#B45309") : Color(.tertiaryLabel))
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(unlocked ? Color(hex: "#FFFBEB") : Color(.secondarySystemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(unlocked ? Color(hex: "#FDE68A") : .clear, lineWidth: 1)
                )
            }
        }
        .padding(.bottom, 32)
    }
}
