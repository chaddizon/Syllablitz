import SwiftUI

enum AppScreen {
    case menu
    case generating
    case playing
    case results
    case customize
    case interstitial
}

struct ContentView: View {
    @StateObject private var profile = ProfileStore.shared
    @StateObject private var ads = AdManager.shared
    @StateObject private var purchases = PurchaseManager.shared

    @State private var screen: AppScreen = .menu
    @State private var roundNumber = 0
    @State private var mode: GameMode = .normal
    @State private var joinCode = ""
    @State private var joinError: String?
    @State private var isJoinedLevel = false
    @State private var roundsSinceAd = 0
    @State private var pendingLevelStart: (seed: UInt32?, mode: GameMode, joined: Bool)?

    @State private var currentLevel: GeneratedLevel?
    @State private var gameViewModel: GameViewModel?
    @State private var roundOutcome: RoundOutcome?
    @State private var newlyUnlocked: [String] = []

    var body: some View {
        Group {
            switch screen {
            case .menu:
                MenuView(
                    mode: $mode, joinCode: $joinCode, profile: profile, purchases: purchases,
                    joinError: joinError,
                    onStart: { beginLevel(seed: nil, mode: mode, joined: false) },
                    onJoin: handleJoinCode,
                    onCustomize: { screen = .customize }
                )
            case .customize:
                CustomizeView(profile: profile, purchases: purchases, onBack: { screen = .menu })
            case .interstitial:
                InterstitialGateView(onDone: handleInterstitialDone)
            case .generating:
                GeneratingView(roundNumber: roundNumber)
            case .playing:
                if let vm = gameViewModel {
                    GameView(
                        viewModel: vm, roundNumber: roundNumber, avatar: profile.avatar,
                        adsRemoved: purchases.hasRemovedAds,
                        onFinished: handleRoundFinished,
                        onQuit: { screen = .menu }
                    )
                }
            case .results:
                if let level = currentLevel, let outcome = roundOutcome {
                    ResultsView(
                        level: level, roundNumber: roundNumber, outcome: outcome,
                        newlyUnlocked: newlyUnlocked, playerName: profile.playerName, avatar: profile.avatar,
                        onNextLevel: { beginLevel(seed: nil, mode: mode, joined: false) },
                        onMainMenu: { screen = .menu },
                        purchases: purchases
                    )
                }
            }
        }
        .onAppear { ads.start() }
    }

    private func beginLevel(seed: UInt32?, mode: GameMode, joined: Bool) {
        // Never show an interstitial before the very first round — only
        // on subsequent "next level" transitions, and capped so it's not
        // on literally every round.
        let shouldShowAd = !purchases.hasRemovedAds
            && roundNumber > 0
            && roundsSinceAd >= AdManager.interstitialFrequency

        if shouldShowAd {
            pendingLevelStart = (seed, mode, joined)
            screen = .interstitial
            return
        }
        actuallyStartLevel(seed: seed, mode: mode, joined: joined)
    }

    private func actuallyStartLevel(seed: UInt32?, mode: GameMode, joined: Bool) {
        isJoinedLevel = joined
        roundNumber += 1
        screen = .generating

        // Generation is synchronous but can take a moment on Hard mode's
        // harder attempts — hop off the main thread so the "Building
        // level…" spinner actually gets to paint first.
        DispatchQueue.global(qos: .userInitiated).async {
            let resolvedSeed = seed ?? mintSeed()
            let level = LevelGenerator.generate(seed: resolvedSeed, mode: mode)
            DispatchQueue.main.async {
                self.currentLevel = level
                self.gameViewModel = GameViewModel(level: level, isJoinedLevel: joined)
                self.screen = .playing
            }
        }
    }

    private func handleInterstitialDone() {
        roundsSinceAd = 0
        guard let pending = pendingLevelStart else { return }
        pendingLevelStart = nil
        actuallyStartLevel(seed: pending.seed, mode: pending.mode, joined: pending.joined)
    }

    private func handleJoinCode() {
        guard let decoded = LevelCode.decode(joinCode) else {
            joinError = "That code doesn't look right."
            return
        }
        joinError = nil
        mode = decoded.mode
        beginLevel(seed: decoded.seed, mode: decoded.mode, joined: true)
    }

    private func handleRoundFinished(_ outcome: RoundOutcome) {
        roundsSinceAd += 1
        roundOutcome = outcome
        newlyUnlocked = profile.recordRound(outcome)
        screen = .results
    }
}

#Preview {
    ContentView()
}
