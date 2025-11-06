//
//  HapticManager.swift
//  Ryze by Jules
//
//  Manages haptic feedback (vibrations)
//

import UIKit
import SwiftUI

class HapticManager {
    static let shared = HapticManager()

    private let impactGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()

    private init() {
        impactGenerator.prepare()
    }

    /// Vibrer un certain nombre de fois (selon le numéro de rakat)
    func vibrateForRakat(_ rakatNumber: Int) {
        print("📳 Vibration \(rakatNumber) fois pour la rakat \(rakatNumber)")

        // Vibrer autant de fois que le numéro de rakat
        for i in 0..<rakatNumber {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.5) {
                self.impactGenerator.impactOccurred(intensity: 1.0)
                print("  📳 Vibration \(i + 1)/\(rakatNumber)")
            }
        }
    }

    /// Vibration simple pour confirmation
    func vibrateOnce(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Vibration de succès
    func vibrateSuccess() {
        notificationGenerator.notificationOccurred(.success)
    }

    /// Vibration d'erreur
    func vibrateError() {
        notificationGenerator.notificationOccurred(.error)
    }
}
