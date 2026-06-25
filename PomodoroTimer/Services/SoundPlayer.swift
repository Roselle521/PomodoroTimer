import AVFoundation
import AppKit

final class SoundPlayer {
    static let shared = SoundPlayer()

    func play() {
        if let sound = NSSound(named: "Glass") {
            sound.play()
        } else {
            NSSound.beep()
        }
    }
}
