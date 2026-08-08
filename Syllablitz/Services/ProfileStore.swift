import Foundation
import Combine

struct PlayerStats: Codable, Equatable {
    var roundsCompleted: Int = 0
    var unlockedAchievements: Set<String> = []
}

/// Local persistence for everything that should survive app relaunches
/// but doesn't need to be shared with other players: name, avatar,
/// achievement progress. UserDefaults is the right tool here — it's
/// simple key-value state, no need for CloudKit or a database.
///
/// The shared leaderboard is the one thing that genuinely needs to sync
/// across devices/players — see LeaderboardService for that, which uses
/// CloudKit's public database instead.
final class ProfileStore: ObservableObject {
    static let shared = ProfileStore()

    private enum Keys {
        static let playerName = "playerName"
        static let avatarConfig = "avatarConfig"
        static let playerStats = "playerStats"
    }

    @Published var playerName: String {
        didSet { UserDefaults.standard.set(playerName, forKey: Keys.playerName) }
    }

    @Published var avatar: AvatarConfig {
        didSet {
            if let data = try? JSONEncoder().encode(avatar) {
                UserDefaults.standard.set(data, forKey: Keys.avatarConfig)
            }
        }
    }

    @Published var stats: PlayerStats {
        didSet {
            if let data = try? JSONEncoder().encode(stats) {
                UserDefaults.standard.set(data, forKey: Keys.playerStats)
            }
        }
    }

    private init() {
        let defaults = UserDefaults.standard
        self.playerName = defaults.string(forKey: Keys.playerName) ?? ""

        if let data = defaults.data(forKey: Keys.avatarConfig),
           let decoded = try? JSONDecoder().decode(AvatarConfig.self, from: data) {
            self.avatar = decoded
        } else {
            self.avatar = .default
        }

        if let data = defaults.data(forKey: Keys.playerStats),
           let decoded = try? JSONDecoder().decode(PlayerStats.self, from: data) {
            self.stats = decoded
        } else {
            self.stats = PlayerStats()
        }
    }

    /// Records a completed round's outcome, updates rounds-completed,
    /// evaluates achievements, persists everything, and returns any
    /// newly-unlocked achievement ids for the results screen to show.
    @discardableResult
    func recordRound(_ outcome: RoundOutcome) -> [String] {
        let newRoundsCompleted = stats.roundsCompleted + 1
        let newlyUnlocked = AchievementEvaluator.evaluate(
            outcome: outcome,
            alreadyUnlocked: stats.unlockedAchievements,
            roundsCompletedIncludingThis: newRoundsCompleted
        )

        var next = stats
        next.roundsCompleted = newRoundsCompleted
        next.unlockedAchievements.formUnion(newlyUnlocked)
        stats = next

        return newlyUnlocked
    }
}
