import Foundation

/// A small, fast, seedable PRNG (mulberry32-style). Same seed always
/// produces the same sequence — this is what makes a level's entire
/// board a pure function of its seed, so a short code can reproduce it
/// exactly for someone else.
struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt32

    init(seed: UInt32) {
        self.state = seed
    }

    /// Returns a value in [0, 1), matching the JS implementation's shape
    /// so the two behave the same way conceptually (not bit-identical
    /// output, since this is an independent implementation — but the
    /// same algorithm family).
    mutating func nextUnit() -> Double {
        state = state &+ 0x6D2B79F5
        var t = state
        t = (t ^ (t >> 15)) &* (t | 1)
        t ^= t &+ (t ^ (t >> 7)) &* (t | 61)
        return Double((t ^ (t >> 14))) / Double(UInt32.max)
    }

    mutating func next() -> UInt64 {
        UInt64(nextUnit() * Double(UInt64.max))
    }
}

func mintSeed() -> UInt32 {
    UInt32.random(in: 0...UInt32.max)
}
