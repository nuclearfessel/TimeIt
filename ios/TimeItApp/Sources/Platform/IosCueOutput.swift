import AVFoundation
import TimeItCore
import UIKit

/// iOS primitives behind the shared CueController. Same strategy as the
/// Flutter app: beeps mix with other audio, while "Lower music" holds a
/// near-silent looping stream under a duck-others session for the whole
/// running workout. Audio failures never stop the timer.
final class IosCueOutput: NSObject, CueOutput {
    private var beep: AVAudioPlayer?
    private var hold: AVAudioPlayer?
    /// A workout is running: keep a silent stream playing so iOS lets the app run in the background.
    private var running = false
    /// "Lower music" is in effect: the session also ducks other apps' audio.
    private var ducking = false

    override init() {
        super.init()
        applySession(duck: false)
    }

    private func applySession(duck: Bool) {
        let session = AVAudioSession.sharedInstance()
        var options: AVAudioSession.CategoryOptions = [.mixWithOthers]
        if duck { options.insert(.duckOthers) }
        try? session.setCategory(.playback, mode: .default, options: options)
        try? session.setActive(true)
    }

    private func player(_ name: String) -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "wav") else { return nil }
        return try? AVAudioPlayer(contentsOf: url)
    }

    func playTone(tone: AlertTone, emphasis: Bool, volume: Double) {
        beep?.stop()
        let name = "tone_\(tone.jsonName)" + (emphasis ? "_emphasis" : "")
        guard let p = player(name) else { return }
        p.volume = Float(min(max(volume, 0), 1))
        p.prepareToPlay()
        p.play()
        beep = p
    }

    func vibrate(kind: CueKind) {
        let style: UIImpactFeedbackGenerator.FeedbackStyle
        if kind == CueKind.countdown {
            style = .light
        } else if kind == CueKind.complete {
            style = .heavy
        } else {
            style = .medium
        }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    func setDuckHold(active: Bool) {
        guard ducking != active else { return }
        ducking = active
        applyHold()
    }

    func setWorkoutRunning(active: Bool) {
        guard running != active else { return }
        running = active
        applyHold()
    }

    /// (Re)builds the audio session: a near-silent loop plays while a workout runs (background
    /// audio) or music is lowered; the session only ducks other audio when `ducking`.
    private func applyHold() {
        hold?.stop()
        hold = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        applySession(duck: ducking)
        guard running || ducking else { return }
        // Near-inaudible tone (not digital silence) keeps the session alive.
        if let p = player("silence") {
            p.numberOfLoops = -1
            p.volume = 1
            p.play()
            hold = p
        }
    }

    func release() {
        setWorkoutRunning(active: false)
        setDuckHold(active: false)
        beep?.stop()
        beep = nil
    }
}

/// Monotonic milliseconds for the engine (keeps counting through sleep).
final class SystemMonotonicClock: NSObject, MonotonicClock {
    func nowMs() -> Int64 {
        Int64(clock_gettime_nsec_np(CLOCK_MONOTONIC) / 1_000_000)
    }
}
