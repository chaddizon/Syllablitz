import Foundation

// MARK: - Trie

/// A trie over the dictionary lets generation prune any fragment chain
/// that can't possibly become a real word, instead of enumerating every
/// raw permutation (which is combinatorially impossible past 4-5
/// syllables — 20 tiles at depth 7 is roughly 4×10^8 permutations
/// brute-force, but only a tiny, fast-to-walk fraction of those
/// prefixes are ever real words).
final class DictionaryTrie {
    static let shared = DictionaryTrie()

    private final class Node {
        var children: [Character: Node] = [:]
        var isWord = false
    }

    private let root = Node()

    private init() {
        guard
            let url = Bundle.main.url(forResource: "enable1", withExtension: "txt"),
            let contents = try? String(contentsOf: url, encoding: .utf8)
        else {
            assertionFailure("Could not load enable1.txt for the trie.")
            return
        }
        for line in contents.split(separator: "\n") {
            insert(String(line))
        }
    }

    private func insert(_ word: String) {
        var node = root
        for ch in word {
            if let next = node.children[ch] {
                node = next
            } else {
                let next = Node()
                node.children[ch] = next
                node = next
            }
        }
        node.isWord = true
    }

    private func walk(_ str: String) -> Node? {
        var current = root
        for ch in str {
            guard let next = current.children[ch] else { return nil }
            current = next
        }
        return current
    }

    /// Whether `str` is a prefix of at least one dictionary word.
    func isPrefix(_ str: String) -> Bool {
        walk(str) != nil
    }

    /// Whether `str` is itself a complete dictionary word.
    func isWord(_ str: String) -> Bool {
        walk(str)?.isWord ?? false
    }
}

// MARK: - Solved word

struct SolvedWord {
    let word: String
    let path: [String]   // uppercase fragments, in order
    let points: Int
}

// MARK: - Generation

enum LevelGenerator {
    private static let maxGenerationAttempts = 400
    private static let maxRepairAttempts = 60

    /// Every valid word reachable by concatenating an ordered
    /// subsequence of `bank` (each tile used at most once), searched via
    /// the trie so dead branches die immediately.
    private static func solve(bank: [String], maxSyllables: Int) -> [String: [String]] {
        var found: [String: [String]] = [:]
        var path: [String] = []
        let trie = DictionaryTrie.shared

        func recurse(remaining: [String], builtSoFar: String) {
            if path.count >= maxSyllables { return }
            for i in remaining.indices {
                let frag = remaining[i]
                let candidate = builtSoFar + frag
                guard trie.isPrefix(candidate) else { continue }

                path.append(frag)
                if candidate.count >= 3, trie.isWord(candidate) {
                    if found[candidate] == nil || path.count > found[candidate]!.count {
                        found[candidate] = path
                    }
                }
                var next = remaining
                next.remove(at: i)
                recurse(remaining: next, builtSoFar: candidate)
                path.removeLast()
            }
        }

        recurse(remaining: bank, builtSoFar: "")
        return found
    }

    private static func unusedTiles(bank: [String], found: [String: [String]]) -> [String] {
        var used = Set<String>()
        for path in found.values { used.formUnion(path) }
        return bank.filter { !used.contains($0) }
    }

    private static func weightedSample(pool: [WeightedFragment], k: Int, rng: inout SeededGenerator) -> [String] {
        var chosen = Set<String>()
        let weights = pool.map { sqrt(Double($0.frequency)) }
        let total = weights.reduce(0, +)
        var guardCount = 0
        while chosen.count < k, guardCount < 2000 {
            guardCount += 1
            var r = rng.nextUnit() * total
            for (i, p) in pool.enumerated() {
                r -= weights[i]
                if r <= 0 {
                    chosen.insert(p.fragment)
                    break
                }
            }
        }
        return Array(chosen)
    }

    private static func weightedPick(pool: [WeightedFragment], excluding: Set<String>, rng: inout SeededGenerator) -> String {
        let candidates = pool.filter { !excluding.contains($0.fragment) }
        let weights = candidates.map { sqrt(Double($0.frequency)) }
        let total = weights.reduce(0, +)
        var r = rng.nextUnit() * total
        for (i, p) in candidates.enumerated() {
            r -= weights[i]
            if r <= 0 { return p.fragment }
        }
        return candidates.last?.fragment ?? pool[0].fragment
    }

    /// Swaps out only the tiles that never appear in any findable word,
    /// one at a time, keeping the swap only if it doesn't regress word
    /// count or best-word length. Much cheaper than resampling the whole
    /// board hoping for full coverage.
    private static func repairCoverage(
        bank: [String], found: [String: [String]], pool: [WeightedFragment],
        rng: inout SeededGenerator, minWords: Int, minSyllables: Int, maxSyllables: Int
    ) -> (bank: [String], found: [String: [String]]) {
        var currentBank = bank
        var currentFound = found

        for _ in 0..<maxRepairAttempts {
            let unused = unusedTiles(bank: currentBank, found: currentFound)
            if unused.isEmpty { break }

            let victim = unused[Int(rng.nextUnit() * Double(unused.count))]
            guard let idx = currentBank.firstIndex(of: victim) else { continue }
            let replacement = weightedPick(pool: pool, excluding: Set(currentBank), rng: &rng)

            var trialBank = currentBank
            trialBank[idx] = replacement
            let trialFound = solve(bank: trialBank, maxSyllables: maxSyllables)
            guard !trialFound.isEmpty else { continue }

            let trialBest = trialFound.values.map(\.count).max() ?? 0
            let trialUnused = unusedTiles(bank: trialBank, found: trialFound).count

            if trialFound.count >= minWords, trialBest >= minSyllables, trialUnused < unused.count {
                currentBank = trialBank
                currentFound = trialFound
            }
        }
        return (currentBank, currentFound)
    }

    private static func format(seed: UInt32, mode: GameMode, bank: [String], found: [String: [String]]) -> GeneratedLevel {
        let words: [SolvedWord] = found.map { word, path in
            SolvedWord(word: word, path: path.map { $0.uppercased() }, points: ScoringEngine.points(for: word.count))
        }
        let best = words.max {
            ($0.path.count, $0.points) < ($1.path.count, $1.points)
        }!
        let display = words.sorted { $0.points > $1.points }

        return GeneratedLevel(
            seed: seed,
            mode: mode,
            code: LevelCode.encode(seed: seed, mode: mode),
            syllables: bank.map { $0.uppercased() },
            words: display,
            bestWord: best
        )
    }

    /// Generates a level whose best word uses at least the mode's
    /// syllable target, then repairs the board so every tile is usable.
    /// Fully deterministic from `seed` and `mode`.
    static func generate(seed: UInt32, mode: GameMode) -> GeneratedLevel {
        var rng = SeededGenerator(seed: seed)
        let config = mode
        var fallback: (bank: [String], found: [String: [String]], bestSyllables: Int)?

        for _ in 0..<maxGenerationAttempts {
            let bank = weightedSample(pool: config.pool, k: config.tileCount, rng: &rng)
            let found = solve(bank: bank, maxSyllables: config.maxSyllables)
            guard !found.isEmpty else { continue }

            let bestSyllables = found.values.map(\.count).max() ?? 0
            if found.count >= config.minWords, bestSyllables >= config.minBestSyllables {
                let repaired = repairCoverage(
                    bank: bank, found: found, pool: config.pool, rng: &rng,
                    minWords: config.minWords, minSyllables: config.minBestSyllables, maxSyllables: config.maxSyllables
                )
                return format(seed: seed, mode: mode, bank: repaired.bank, found: repaired.found)
            }
            if fallback == nil || bestSyllables > fallback!.bestSyllables {
                fallback = (bank, found, bestSyllables)
            }
        }

        let fb = fallback!
        let repaired = repairCoverage(
            bank: fb.bank, found: fb.found, pool: config.pool, rng: &rng,
            minWords: config.minWords, minSyllables: fb.bestSyllables, maxSyllables: config.maxSyllables
        )
        return format(seed: seed, mode: mode, bank: repaired.bank, found: repaired.found)
    }
}

struct GeneratedLevel {
    let seed: UInt32
    let mode: GameMode
    let code: String
    let syllables: [String]
    let words: [SolvedWord]
    let bestWord: SolvedWord
}
