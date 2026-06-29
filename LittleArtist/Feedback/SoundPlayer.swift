import AudioToolbox
import AVFoundation

/// Plays short feedback sounds. Falls back to built-in iOS system sounds so the app has
/// audio with zero bundled assets; custom .caf files can be dropped into Resources/Sounds
/// later and referenced by name. Configured to mix politely and stay silent-switch aware.
@MainActor
final class SoundPlayer {
    static let shared = SoundPlayer()

    private var players: [String: AVAudioPlayer] = [:]

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    /// A gentle blip when a step is finished.
    func stepComplete() { play(named: "step_complete", fallback: 1104) }

    /// A bigger flourish when the whole drawing is done.
    func celebrate() { play(named: "celebrate", fallback: 1025) }

    private func play(named name: String, fallback systemID: SystemSoundID) {
        if let player = loadPlayer(named: name) {
            player.currentTime = 0
            player.play()
        } else {
            AudioServicesPlaySystemSound(systemID)
        }
    }

    private func loadPlayer(named name: String) -> AVAudioPlayer? {
        if let cached = players[name] { return cached }
        guard let url = Bundle.main.url(forResource: name, withExtension: "caf", subdirectory: "Sounds")
            ?? Bundle.main.url(forResource: name, withExtension: "caf") else { return nil }
        let player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        players[name] = player
        return player
    }
}
