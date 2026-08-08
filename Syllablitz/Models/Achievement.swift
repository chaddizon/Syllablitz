import Foundation

struct Achievement: Identifiable {
    let id: String
    let name: String
    let description: String
}

enum Achievements {
    static let all: [Achievement] = [
        Achievement(id: "first_word", name: "First Word", description: "Submit your first word"),
        Achievement(id: "wordsmith", name: "Wordsmith", description: "Build a word 10+ letters long"),
        Achievement(id: "century", name: "Century", description: "Score 100+ points in a single round"),
        Achievement(id: "double_century", name: "Double Century", description: "Score 200+ points in a single round"),
        Achievement(id: "triple_century", name: "Triple Century", description: "Score 300+ points in a single round"),
        Achievement(id: "checkmate", name: "Checkmate", description: "Score 400+ points in a single round"),
        Achievement(id: "solid_gold", name: "Solid Gold", description: "Score 500+ points in a single round"),
        Achievement(id: "perfect_round", name: "Perfect Round", description: "Find the best possible word in a level"),
        Achievement(id: "purist", name: "Purist", description: "Score 200+ points in a round without using a hint"),
        Achievement(id: "rival", name: "Rival", description: "Play a level using someone else's shared code"),
        Achievement(id: "regular", name: "Regular", description: "Complete 10 rounds"),
        Achievement(id: "marathoner", name: "Marathoner", description: "Complete 25 rounds"),
        Achievement(id: "hard_ironclad", name: "Ironclad", description: "Score 300+ in Hard mode without using a hint"),
        Achievement(id: "hard_hunter", name: "Word Hunter", description: "Find 80% of all possible words in a Hard mode round"),
        Achievement(id: "aurora_near_perfect", name: "Near Perfect", description: "Find 90% of all possible words in a Hard mode round"),
        Achievement(id: "ember_mythic", name: "Mythic", description: "Score 400+ in Hard mode without using a hint"),
        Achievement(id: "hard_completionist", name: "Completionist", description: "Find every possible word in a Hard mode round"),
        Achievement(id: "pack_hunter", name: "Pack Hunter", description: "Find 20+ words in a single round"),
        Achievement(id: "apex", name: "Apex", description: "Score 150+ points in a round where you also find the best possible word"),
        Achievement(id: "iceberg", name: "Iceberg", description: "Earn 75+ seconds of bonus time in a single round"),
        Achievement(id: "streak", name: "Streak", description: "Submit 6 words in a row without pressing Clear"),
    ]

    static func name(for id: String) -> String {
        all.first(where: { $0.id == id })?.name ?? id
    }
}

/// The signals a completed round needs to report so achievements can be
/// evaluated against it.
struct RoundOutcome {
    let foundWords: [FoundWord]
    let score: Int
    let hintUsed: Bool
    let bonusSeconds: Int
    let maxStreak: Int
    let mode: GameMode
    let bestWord: String
    let totalFindableWords: Int
    let isJoinedLevel: Bool
}

enum AchievementEvaluator {
    /// Returns the ids of achievements newly earned by this round, given
    /// what's already unlocked and the running rounds-completed count
    /// (which already includes this round).
    static func evaluate(
        outcome: RoundOutcome,
        alreadyUnlocked: Set<String>,
        roundsCompletedIncludingThis: Int
    ) -> [String] {
        let isHard = outcome.mode == .hard
        let coverage = outcome.totalFindableWords > 0
            ? Double(outcome.foundWords.count) / Double(outcome.totalFindableWords)
            : 0

        let conditions: [String: Bool] = [
            "first_word": !outcome.foundWords.isEmpty,
            "wordsmith": outcome.foundWords.contains { $0.text.count >= 10 },
            "century": outcome.score >= 100,
            "double_century": outcome.score >= 200,
            "triple_century": outcome.score >= 300,
            "checkmate": outcome.score >= 400,
            "solid_gold": outcome.score >= 500,
            "perfect_round": outcome.foundWords.contains { $0.text == outcome.bestWord },
            "purist": outcome.score >= 200 && !outcome.hintUsed,
            "rival": outcome.isJoinedLevel,
            "regular": roundsCompletedIncludingThis >= 10,
            "marathoner": roundsCompletedIncludingThis >= 25,
            "hard_ironclad": isHard && outcome.score >= 300 && !outcome.hintUsed,
            "hard_hunter": isHard && coverage >= 0.8,
            "aurora_near_perfect": isHard && coverage >= 0.9,
            "ember_mythic": isHard && outcome.score >= 400 && !outcome.hintUsed,
            "hard_completionist": isHard && coverage >= 1.0,
            "pack_hunter": outcome.foundWords.count >= 20,
            "apex": outcome.score >= 150 && outcome.foundWords.contains { $0.text == outcome.bestWord },
            "iceberg": outcome.bonusSeconds >= 75,
            "streak": outcome.maxStreak >= 6,
        ]

        return conditions
            .filter { $0.value && !alreadyUnlocked.contains($0.key) }
            .map(\.key)
    }
}
