import SwiftUI
import UIKit

struct ResultsView: View {
    let level: GeneratedLevel
    let roundNumber: Int
    let outcome: RoundOutcome
    let newlyUnlocked: [String]
    let playerName: String
    let avatar: AvatarConfig
    let onNextLevel: () -> Void
    let onMainMenu: () -> Void
    @ObservedObject var purchases: PurchaseManager

    @State private var leaderboard: [LeaderboardEntry]?
    @State private var copyLabel = "Copy code"
    @State private var didSubmit = false

    private var maxPossibleScore: Int {
        level.words.reduce(0) { $0 + $1.points }
    }

    private var sortedFound: [FoundWord] {
        outcome.foundWords.sorted { $0.points > $1.points }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if !newlyUnlocked.isEmpty {
                    VStack(spacing: 8) {
                        ForEach(newlyUnlocked, id: \.self) { id in
                            achievementToast(id)
                        }
                    }
                }

                HStack(spacing: 16) {
                    AvatarView(config: avatar, size: 64)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Level \(roundNumber) complete")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.secondary)
                        Text("\(outcome.score) points")
                            .font(.system(size: 34, weight: .bold))
                    }
                }
                Text("out of a possible \(maxPossibleScore) across all \(level.words.count) findable words")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .padding(.top, -20)

                codeBlock

                if !sortedFound.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Your words")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.secondary)
                        ForEach(sortedFound) { word in
                            HStack {
                                Text(word.text.capitalized)
                                    .font(.system(size: 18, weight: .medium))
                                Spacer()
                                Text("+\(word.points)")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(.secondarySystemBackground)))
                        }
                    }
                } else {
                    Text("No words found this round.")
                        .foregroundColor(.secondary)
                }

                bestWordBlock
                leaderboardBlock

                Button(action: onNextLevel) {
                    Text("Next level")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.teal.opacity(0.8)))
                }
                .padding(.top, 8)

                Button(action: onMainMenu) {
                    Text("Main menu")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(.secondarySystemBackground)))
                }
                .padding(.top, 8)

                HStack {
                    Spacer()
                    RemoveAdsPrompt(purchases: purchases)
                    Spacer()
                }
                .padding(.top, 10)
            }
            .padding(.horizontal, 20)
            .padding(.top, 24)
            .padding(.bottom, 40)
        }
        .onAppear(perform: submitScoreOnce)
    }

    private func achievementToast(_ id: String) -> some View {
        HStack(spacing: 12) {
            Text("🏆").font(.system(size: 24))
            VStack(alignment: .leading, spacing: 1) {
                Text("Achievement unlocked: \(Achievements.name(for: id))")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(hex: "#92400E"))
                if let desc = Achievements.all.first(where: { $0.id == id })?.description {
                    Text(desc)
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "#B45309"))
                }
            }
            Spacer()
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(hex: "#FFFBEB")))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color(hex: "#FDE68A"), lineWidth: 1))
    }

    private var codeBlock: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text("LEVEL CODE ·")
                    Text(level.mode.label.uppercased())
                        .foregroundColor(level.mode == .hard ? .purple : .teal)
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                Text(level.code)
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
            }
            Spacer()
            Button(action: copyCode) {
                Text(copyLabel)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.teal.opacity(0.8)))
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(.secondarySystemBackground)))
    }

    private var bestWordBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Best possible word")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.secondary)
            VStack(alignment: .leading, spacing: 6) {
                Text(level.bestWord.word.capitalized)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("worth \(level.bestWord.points) points · \(level.bestWord.path.count) tiles — built from \(level.bestWord.path.joined(separator: " + "))")
                    .font(.system(size: 13))
                    .foregroundColor(Color(white: 0.75))
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.black))
        }
    }

    private var leaderboardBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Leaderboard for this level")
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(.secondary)

            if let leaderboard {
                ForEach(Array(leaderboard.prefix(8).enumerated()), id: \.element.id) { i, entry in
                    HStack {
                        Text("\(i + 1).")
                            .foregroundColor(.secondary)
                        AvatarView(config: entry.avatar ?? .default, size: 22)
                        Text(entry.name)
                            .font(.system(size: 14, weight: .medium))
                        Spacer()
                        Text("\(entry.score)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color(.secondarySystemBackground)))
                }
            } else {
                Text("Loading scores…")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
        }
    }

    private func submitScoreOnce() {
        guard !didSubmit else { return }
        didSubmit = true
        let name = playerName.trimmingCharacters(in: .whitespaces).isEmpty ? "Anonymous" : playerName

        // CloudKit's own setup (CKContainer.default()) can genuinely
        // block — not just fail — when the Simulator has no signed-in
        // iCloud account or the capability isn't fully configured. So
        // this whole call, including the very first touch of
        // LeaderboardService.shared, happens off the main thread. A
        // timeout guarantees the screen still becomes usable even if
        // CloudKit never responds at all.
        DispatchQueue.global(qos: .userInitiated).async {
            var didComplete = false

            func finish(_ result: Result<[LeaderboardEntry], Error>) {
                DispatchQueue.main.async {
                    guard !didComplete else { return }
                    didComplete = true
                    switch result {
                    case .success(let entries):
                        leaderboard = entries
                    case .failure:
                        leaderboard = []
                    }
                }
            }

            LeaderboardService.shared.submitScore(
                levelCode: level.code, playerName: name, score: outcome.score, avatar: avatar,
                completion: finish
            )

            DispatchQueue.global().asyncAfter(deadline: .now() + 8) {
                finish(.success([]))
            }
        }
    }

    private func copyCode() {
        UIPasteboard.general.string = level.code
        copyLabel = "Copied!"
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { copyLabel = "Copy code" }
    }
}
