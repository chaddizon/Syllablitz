import Foundation

enum GameMode: String, CaseIterable, Codable {
    case normal
    case hard

    var label: String {
        switch self {
        case .normal: return "Normal"
        case .hard: return "Hard"
        }
    }

    var pool: [WeightedFragment] {
        switch self {
        case .normal: return NormalFragmentPool
        case .hard: return HardFragmentPool
        }
    }

    var tileCount: Int {
        switch self {
        case .normal: return 28
        case .hard: return 24
        }
    }

    var maxSyllables: Int {
        switch self {
        case .normal: return 6
        case .hard: return 7
        }
    }

    var minBestSyllables: Int {
        switch self {
        case .normal: return 5
        case .hard: return 5
        }
    }

    var minWords: Int {
        switch self {
        case .normal: return 30
        case .hard: return 15
        }
    }
}

/// Encodes seed+mode as a short shareable code (e.g. "N00A1B2C"), and
/// decodes one back. Mode is baked into the code itself so a shared
/// level always reproduces the same challenge regardless of which mode
/// the receiving player currently has selected.
enum LevelCode {
    private static let alphabet = Array("0123456789abcdefghijklmnopqrstuvwxyz")

    static func encode(seed: UInt32, mode: GameMode) -> String {
        let prefix = mode == .hard ? "H" : "N"
        var value = UInt64(seed)
        var digits: [Character] = []
        if value == 0 { digits = ["0"] }
        while value > 0 {
            let remainder = Int(value % 36)
            digits.append(alphabet[remainder])
            value /= 36
        }
        var body = String(digits.reversed())
        while body.count < 6 {
            body = "0" + body
        }
        return prefix + body.uppercased()
    }

    static func decode(_ code: String) -> (seed: UInt32, mode: GameMode)? {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard let first = trimmed.first, first == "N" || first == "H" else { return nil }
        let mode: GameMode = first == "H" ? .hard : .normal
        let body = String(trimmed.dropFirst()).lowercased()
        guard !body.isEmpty, body.allSatisfy({ alphabet.contains($0) }) else { return nil }

        var value: UInt64 = 0
        for ch in body {
            guard let index = alphabet.firstIndex(of: ch) else { return nil }
            value = value * 36 + UInt64(index)
            if value > UInt64(UInt32.max) { return nil }
        }
        return (UInt32(value), mode)
    }
}
