import AVFoundation
import UIKit

/// Central place for the game's non-visual feedback:
/// - A quiet two-note success chime, synthesized directly into a PCM
///   buffer (no bundled audio file needed — tunable entirely in code,
///   same idea as generating it with the Web Audio API).
/// - A haptic buzz on invalid/duplicate submissions. No sound on
///   failure — haptic only, so a miss doesn't feel punishing.
final class FeedbackManager {
    static let shared = FeedbackManager()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var successBuffer: AVAudioPCMBuffer?
    private let errorFeedback = UINotificationFeedbackGenerator()

    // Mono, 44.1kHz — used for BOTH the engine connection and the buffer
    // itself. The original bug: the connection was made with format:
    // nil, which defaults to a stereo connection, while the buffer was
    // built explicitly mono. Scheduling a mono buffer on a
    // stereo-connected node throws an Objective-C NSException — which
    // Swift's try/catch cannot catch, since it isn't a Swift `throws`
    // error. The fix is preventing the mismatch, not catching it.
    private let audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)

    private init() {
        configureAudioSession()
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: audioFormat)
        successBuffer = makeSuccessChimeBuffer()
        try? engine.start()
        errorFeedback.prepare()
    }

    private func configureAudioSession() {
        do {
            // .ambient respects the silent switch, same spirit as a casual
            // game sound effect should — the person can mute it physically.
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Non-fatal — sound just won't play if this fails.
        }
    }

    /// A quick, quiet chime that glides 600Hz → 880Hz with a fast attack
    /// and fast decay, ~200ms total — meant to register, not announce.
    private func makeSuccessChimeBuffer() -> AVAudioPCMBuffer? {
        let sampleRate = 44_100.0
        let duration = 0.2
        let frameCount = AVAudioFrameCount(sampleRate * duration)

        guard
            let format = audioFormat,
            let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)
        else {
            return nil
        }
        buffer.frameLength = frameCount
        let channel = buffer.floatChannelData![0]

        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let progress = t / duration
            let frequency = 600.0 * pow(880.0 / 600.0, progress)

            let attack = 0.015
            let envelope: Double = t < attack
                ? t / attack
                : max(0, 1.0 - (t - attack) / (duration - attack))

            let sample = sin(2.0 * .pi * frequency * t) * envelope * 0.18
            channel[frame] = Float(sample)
        }
        return buffer
    }

    /// Call on a valid, newly-scored word submission.
    func playSuccess() {
        guard let buffer = successBuffer else { return }

        // Defensive: if the engine stopped for any reason mid-session
        // (audio session interruption, route change, etc.), scheduling
        // a buffer on a stopped engine can itself throw. Restart it
        // first rather than assuming it's still running.
        if !engine.isRunning {
            try? engine.start()
        }
        guard engine.isRunning else { return }

        player.scheduleBuffer(buffer, at: nil, options: [.interrupts], completionHandler: nil)
        if !player.isPlaying {
            player.play()
        }
    }

    /// Call on an invalid or already-found submission.
    func playError() {
        errorFeedback.notificationOccurred(.error)
    }
}
