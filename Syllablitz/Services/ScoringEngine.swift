import Foundation

/// Length-based scoring, weighted so longer words are worth disproportionately
/// more than short ones — the whole point of hunting for a big word.
enum ScoringEngine {
    static func points(for length: Int) -> Int {
        switch length {
        case 0...2: return 0
        case 3: return 1
        case 4: return 2
        case 5: return 4
        case 6: return 6
        case 7: return 9
        case 8: return 12
        case 9: return 16
        case 10: return 20
        default: return 20 + 5 * (length - 10)
        }
    }

    /// Smaller words buy a couple seconds; long words buy a real
    /// cushion — scaled down from the points table so the clock can't
    /// run away, but still rewards hunting for length.
    static func timeBonusSeconds(for length: Int) -> Int {
        switch length {
        case 0...2: return 0
        case 3: return 2
        case 4: return 3
        case 5: return 4
        case 6: return 5
        case 7: return 7
        case 8: return 9
        case 9: return 11
        case 10: return 13
        default: return 13 + 2 * (length - 10)
        }
    }
}

