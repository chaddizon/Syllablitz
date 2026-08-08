import Foundation

/// Loads the bundled ENABLE word list once and answers validity checks
/// entirely offline — no network call, so it stays instant during a
/// timed round.
///
/// Setup: add Resources/enable1.txt to the app target (select it in
/// Xcode's file inspector and confirm "Target Membership" is checked for
/// the Syllablitz target). It's a plain newline-separated lowercase word
/// list, ~1.6MB, ~173k words.
final class WordValidator {
    static let shared = WordValidator()

    private let words: Set<String>

    private init() {
        guard
            let url = Bundle.main.url(forResource: "enable1", withExtension: "txt"),
            let contents = try? String(contentsOf: url, encoding: .utf8)
        else {
            self.words = []
            assertionFailure("Could not load enable1.txt — make sure it's added to the app target's bundle resources.")
            return
        }

        let lines = contents
            .split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }

        self.words = Set(lines)
    }

    /// Whether `word` is a valid dictionary word. Requires at least 3 letters.
    func isValid(_ word: String) -> Bool {
        let normalized = word.lowercased()
        guard normalized.count >= 3 else { return false }
        return words.contains(normalized)
    }
}
