import Foundation
import Combine

@MainActor
final class GameViewModel: ObservableObject {
    static let shuffleCooldownSeconds = 5
    static let hintCooldownSeconds = 30
    static let hintCost = 5
    static let roundDurationSeconds = 120

    let level: GeneratedLevel
    let isJoinedLevel: Bool

    @Published private(set) var tiles: [SyllableTile]
    @Published private(set) var selectedTileIDs: [UUID] = []
    @Published private(set) var foundWords: [FoundWord] = []
    @Published private(set) var score: Int = 0
    @Published private(set) var timeRemaining: Int
    @Published private(set) var phase: GamePhase = .playing
    @Published private(set) var scorePopup: ScorePopup?
    @Published private(set) var timePopup: ScorePopup?
    @Published private(set) var shakeTrigger: Int = 0
    @Published private(set) var shuffleCooldown: Int = 0
    @Published private(set) var hintCooldown: Int = 0
    @Published private(set) var hintedTileIDs: Set<UUID> = []
    @Published var isPaused: Bool = false {
        didSet {
            guard isPaused != oldValue else { return }
            if isPaused {
                pauseStartDate = Date()
            } else if let pauseStart = pauseStartDate {
                totalPausedDuration += Date().timeIntervalSince(pauseStart)
                pauseStartDate = nil
            }
        }
    }

    /// Called once, the moment the round ends, with everything the
    /// caller needs to record achievements and show results.
    var onFinished: ((RoundOutcome) -> Void)?

    private var timer: AnyCancellable?
    private let solvedWords: [String: SolvedWord]

    private var hintUsed = false
    private var bonusSeconds = 0
    private var streak = 0
    private var maxStreak = 0
    private var finished = false

    // Wall-clock tracking: the timer is recomputed from actual elapsed
    // time every tick rather than blindly subtracted, so it's immune to
    // irregular tick firing, RunLoop hiccups from ad SDK view
    // presentations, or any other real-device-only timing quirk that
    // Simulator rarely reproduces. A tick that fires late, early, or in
    // a burst self-corrects to the true elapsed time instead of
    // compounding into a premature round end.
    private var roundStartDate: Date?
    private var pauseStartDate: Date?
    private var totalPausedDuration: TimeInterval = 0

    init(level: GeneratedLevel, isJoinedLevel: Bool) {
        self.level = level
        self.isJoinedLevel = isJoinedLevel
        self.tiles = level.syllables.map { SyllableTile(text: $0) }
        self.timeRemaining = Self.roundDurationSeconds

        var dict: [String: SolvedWord] = [:]
        for w in level.words { dict[w.word.lowercased()] = w }
        self.solvedWords = dict
    }

    var currentWordSyllables: [String] {
        selectedTileIDs.compactMap { id in tiles.first(where: { $0.id == id })?.text }
    }

    var currentWord: String {
        currentWordSyllables.joined()
    }

    var canHint: Bool {
        hintCooldown == 0 && score >= Self.hintCost && !hintEligibleWords.isEmpty
    }

    /// Words usable as hints: at least 2 tiles (never a single-tile
    /// giveaway), never the best word, never one already found.
    private var hintEligibleWords: [SolvedWord] {
        level.words.filter { word in
            word.path.count >= 2
                && word.word != level.bestWord.word
                && !foundWords.contains(where: { found in found.text == word.word })
        }
    }

    // MARK: - Timer

    func start() {
        guard timer == nil else { return }
        roundStartDate = Date()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    private func tick() {
        guard phase == .playing, !isPaused else { return }
        guard let roundStartDate else { return }

        if shuffleCooldown > 0 { shuffleCooldown -= 1 }
        if hintCooldown > 0 { hintCooldown -= 1 }

        // Recomputed fresh from wall-clock time every tick, not
        // accumulated — self-correcting regardless of how or why a
        // tick fired irregularly.
        let elapsed = Date().timeIntervalSince(roundStartDate) - totalPausedDuration
        let allowedSeconds = Self.roundDurationSeconds + bonusSeconds
        timeRemaining = max(0, allowedSeconds - Int(elapsed))

        if timeRemaining == 0 {
            endRound()
        }
    }

    private func endRound() {
        timer?.cancel()
        timer = nil
        phase = .finished
        guard !finished else { return }
        finished = true

        let outcome = RoundOutcome(
            foundWords: foundWords,
            score: score,
            hintUsed: hintUsed,
            bonusSeconds: bonusSeconds,
            maxStreak: maxStreak,
            mode: level.mode,
            bestWord: level.bestWord.word,
            totalFindableWords: level.words.count,
            isJoinedLevel: isJoinedLevel
        )
        onFinished?(outcome)
    }

    // MARK: - Tile selection

    func toggle(_ tile: SyllableTile) {
        guard phase == .playing, !isPaused else { return }
        if let index = selectedTileIDs.firstIndex(of: tile.id) {
            selectedTileIDs.remove(at: index)
        } else {
            selectedTileIDs.append(tile.id)
        }
    }

    func isSelected(_ tile: SyllableTile) -> Bool {
        selectedTileIDs.contains(tile.id)
    }

    func isHinted(_ tile: SyllableTile) -> Bool {
        hintedTileIDs.contains(tile.id)
    }

    private func clearSelection() {
        selectedTileIDs.removeAll()
    }

    /// Bound to the Clear button specifically — this is what breaks a
    /// Streak, unlike the automatic clear after a successful submit.
    func handleClearButton() {
        streak = 0
        clearSelection()
    }

    // MARK: - Shuffle

    func shuffleTiles() {
        guard shuffleCooldown == 0 else { return }
        tiles.shuffle()
        shuffleCooldown = Self.shuffleCooldownSeconds
    }

    // MARK: - Hint

    func useHint() {
        guard canHint, let pick = hintEligibleWords.randomElement() else { return }

        let ids = pick.path.compactMap { frag in tiles.first(where: { $0.text == frag })?.id }
        hintUsed = true
        score -= Self.hintCost
        hintCooldown = Self.hintCooldownSeconds
        hintedTileIDs = Set(ids)
        clearSelection()

        Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            hintedTileIDs = []
        }
    }

    // MARK: - Submit

    func submit() {
        guard phase == .playing, !isPaused else { return }
        let word = currentWord.lowercased()
        guard word.count >= 3 else { return }

        guard let entry = solvedWords[word] else {
            FeedbackManager.shared.playError()
            shakeTrigger += 1
            return
        }

        guard !foundWords.contains(where: { $0.text == word }) else {
            FeedbackManager.shared.playError()
            shakeTrigger += 1
            clearSelection()
            return
        }

        FeedbackManager.shared.playSuccess()

        foundWords.append(FoundWord(text: word, points: entry.points))
        score += entry.points

        let bonus = ScoringEngine.timeBonusSeconds(for: word.count)
        timeRemaining += bonus
        bonusSeconds += bonus

        streak += 1
        maxStreak = max(maxStreak, streak)

        clearSelection()
        hintedTileIDs = []

        presentScorePopup(points: entry.points)
        presentTimePopup(seconds: bonus)
    }

    private func presentScorePopup(points: Int) {
        let popup = ScorePopup(text: "+\(points)")
        scorePopup = popup
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if scorePopup?.id == popup.id { scorePopup = nil }
        }
    }

    private func presentTimePopup(seconds: Int) {
        let popup = ScorePopup(text: "+\(seconds)s")
        timePopup = popup
        Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            if timePopup?.id == popup.id { timePopup = nil }
        }
    }
}
