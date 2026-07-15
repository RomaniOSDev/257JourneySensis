import AudioToolbox
import UIKit

enum HapticFeedback {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    static func playSuccessSound() {
        AudioServicesPlaySystemSound(1057)
    }

    static func playTickSound() {
        AudioServicesPlaySystemSound(1003)
    }

    static func playPositiveSound() {
        AudioServicesPlaySystemSound(1104)
    }

    static func playVibrate() {
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }

    static func tap() {
        light()
    }

    static func saveComplete() {
        medium()
        playPositiveSound()
    }

    static func achievementUnlocked() {
        success()
        playSuccessSound()
    }

    static func favoriteAdded() {
        light()
        playVibrate()
    }
}
