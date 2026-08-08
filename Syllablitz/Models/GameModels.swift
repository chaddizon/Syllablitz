import Foundation

/// One tappable tile on the board. Has a stable identity independent of its
/// text so selection state works even if two tiles ever shared the same text.
struct SyllableTile: Identifiable, Equatable {
    let id = UUID()
    let text: String
}

/// A word the player successfully built and submitted this round.
struct FoundWord: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let points: Int
}

/// Transient "+N" popup shown next to the score when a word is scored.
struct ScorePopup: Identifiable, Equatable {
    let id = UUID()
    let text: String
}

enum GamePhase: Equatable {
    case playing
    case finished
}
