import SwiftUI
import UIKit

struct GameView: View {
    @ObservedObject var viewModel: GameViewModel
    let roundNumber: Int
    let avatar: AvatarConfig
    let adsRemoved: Bool
    let onFinished: (RoundOutcome) -> Void
    let onQuit: () -> Void

    @Environment(\.scenePhase) private var scenePhase

    private let columns = [
        GridItem(.flexible()), GridItem(.flexible()),
        GridItem(.flexible()), GridItem(.flexible())
    ]

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                header
                tileGrid
                Spacer(minLength: 0)
                buildArea
            }
            .background(Color(.systemBackground))

            if viewModel.isPaused {
                pauseOverlay
            }
        }
        .onAppear {
            viewModel.onFinished = onFinished
            viewModel.start()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // Pause the instant the app isn't fully active — resuming
            // is left to the player tapping Resume on their own timing,
            // rather than auto-resuming the moment the phone unlocks.
            if newPhase != .active, !viewModel.isPaused {
                viewModel.isPaused = true
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Button(action: onQuit) {
                    Text("Quit")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(.secondaryLabel))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color(.secondarySystemBackground)))
                }
                Button(action: { viewModel.isPaused = true }) {
                    Text("Pause")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(.secondaryLabel))
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color(.secondarySystemBackground)))
                }

                Spacer(minLength: 8)

                Text(viewModel.level.code)
                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                    .foregroundColor(Color(.tertiaryLabel))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                AvatarView(config: avatar, size: 26)
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)

            HStack(spacing: 8) {
                Text("LEVEL \(roundNumber)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)

                Text(viewModel.level.mode.label.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule().fill(viewModel.level.mode == .hard ? Color.purple.opacity(0.15) : Color.teal.opacity(0.15))
                    )
                    .foregroundColor(viewModel.level.mode == .hard ? .purple : .teal)

                Spacer()
            }
            .padding(.horizontal, 20)

            HStack {
                Text(timeString)
                    .font(.system(size: 20, weight: .medium, design: .monospaced))
                    .foregroundColor(viewModel.timeRemaining <= 10 ? .red : .primary)

                Spacer()

                ZStack(alignment: .top) {
                    Text("\(viewModel.score)")
                        .font(.system(size: 24, weight: .bold))

                    if let popup = viewModel.scorePopup {
                        Text(popup.text)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.green)
                            .offset(y: -26)
                            .transition(.opacity)
                            .id(popup.id)
                    }
                }
                .animation(.easeOut(duration: 0.7), value: viewModel.scorePopup)
            }
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Tile grid

    private var tileGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(viewModel.tiles) { tile in
                    SyllableTileView(
                        text: tile.text,
                        isSelected: viewModel.isSelected(tile),
                        isHinted: viewModel.isHinted(tile),
                        action: { viewModel.toggle(tile) }
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
    }

    // MARK: - Build area

    private var buildArea: some View {
        VStack(spacing: 16) {
            BuiltWordView(syllables: viewModel.currentWordSyllables)
                .modifier(ShakeEffect(animatableData: CGFloat(viewModel.shakeTrigger)))
                .animation(.linear(duration: 0.4), value: viewModel.shakeTrigger)

            HStack(spacing: 8) {
                Button(action: viewModel.handleClearButton) {
                    Text("Clear")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 15)
                }
                .disabled(viewModel.currentWordSyllables.isEmpty)
                .opacity(viewModel.currentWordSyllables.isEmpty ? 0.4 : 1)

                Button(action: viewModel.shuffleTiles) {
                    Text(viewModel.shuffleCooldown > 0 ? "\(viewModel.shuffleCooldown)s" : "Shuffle")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(viewModel.shuffleCooldown > 0 ? Color.purple.opacity(0.3) : Color.purple.opacity(0.7))
                        )
                }
                .disabled(viewModel.shuffleCooldown > 0)

                Button(action: viewModel.useHint) {
                    Text(viewModel.hintCooldown > 0 ? "\(viewModel.hintCooldown)s" : "Hint")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(viewModel.canHint ? Color.purple.opacity(0.7) : Color.purple.opacity(0.3))
                        )
                }
                .disabled(!viewModel.canHint)

                Button(action: viewModel.submit) {
                    Text("Submit")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(viewModel.currentWordSyllables.isEmpty ? .white : .black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(viewModel.currentWordSyllables.isEmpty ? Color.gray.opacity(0.35) : Color.teal.opacity(0.8))
                        )
                }
                .disabled(viewModel.currentWordSyllables.isEmpty)
            }

            if !adsRemoved {
                GeometryReader { geo in
                    BannerAdView(adUnitID: AdManager.bannerAdUnitID, width: geo.size.width)
                        .frame(width: geo.size.width, height: 50)
                }
                .frame(height: 50)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 24)
        .background(
            Color(.systemBackground)
                .shadow(color: .black.opacity(0.06), radius: 10, y: -4)
        )
    }

    // MARK: - Pause overlay

    private var pauseOverlay: some View {
        VStack(spacing: 12) {
            Button(action: { viewModel.isPaused = false }) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.teal.opacity(0.8)))
            }
            Button(action: onQuit) {
                Text("Main menu")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color(.systemBackground)))
            }
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
    }

    private var timeString: String {
        let minutes = viewModel.timeRemaining / 60
        let seconds = viewModel.timeRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
