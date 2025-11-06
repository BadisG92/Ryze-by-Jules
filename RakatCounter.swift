//
//  RakatCounter.swift
//  Ryze by Jules
//
//  Detects sujud (prostration) movements and counts rakats
//

import Foundation
import CoreMotion

enum PrayerPosition {
    case standing
    case bowing
    case prostrating // Sujud
    case sitting
}

class RakatCounter: ObservableObject {
    @Published var currentRakat: Int = 1
    @Published var sujudCount: Int = 0 // Compte les sujuds dans la rakat actuelle
    @Published var currentPosition: PrayerPosition = .standing
    @Published var totalRakats: Int = 0

    private var lastPosition: PrayerPosition = .standing
    private var positionStartTime: Date = Date()
    private let minPositionDuration: TimeInterval = 0.5 // Durée minimale pour valider une position

    // Seuils de détection (en g)
    private let prostrationThreshold: Double = -0.6 // Descente vers le bas
    private let risingThreshold: Double = 0.5 // Remontée vers le haut
    private let stabilityThreshold: Double = 0.2 // Stabilité pour confirmer la position

    private var lastSignificantMotion: Date = Date()
    private var isStable: Bool = false

    // Callback pour les vibrations
    var onSujudCompleted: ((Int) -> Void)?
    var onRakatCompleted: ((Int) -> Void)?

    func processMotion(acceleration: CMAcceleration, gravity: CMAcceleration) {
        let magnitude = sqrt(
            acceleration.x * acceleration.x +
            acceleration.y * acceleration.y +
            acceleration.z * acceleration.z
        )

        // Détecter si le mouvement est stable
        if magnitude < stabilityThreshold {
            if !isStable {
                isStable = true
                confirmPosition()
            }
        } else {
            isStable = false
            lastSignificantMotion = Date()
        }

        // ========================================
        // DÉTECTION INDÉPENDANTE DE L'ORIENTATION
        // ========================================
        // Le vecteur de gravité pointe toujours vers le bas (vers le centre de la Terre)
        // On projette l'accélération de l'utilisateur sur cet axe vertical
        // pour obtenir le mouvement vertical réel, quelle que soit l'orientation du téléphone

        // Normaliser le vecteur de gravité
        let gravityMagnitude = sqrt(
            gravity.x * gravity.x +
            gravity.y * gravity.y +
            gravity.z * gravity.z
        )

        guard gravityMagnitude > 0.1 else { return } // Sécurité contre division par zéro

        let gravityNormalized = (
            x: gravity.x / gravityMagnitude,
            y: gravity.y / gravityMagnitude,
            z: gravity.z / gravityMagnitude
        )

        // Projection de l'accélération sur l'axe vertical (produit scalaire)
        // Si négatif : mouvement vers le bas (descente en sujud)
        // Si positif : mouvement vers le haut (remontée du sujud)
        let verticalAcceleration = -(
            acceleration.x * gravityNormalized.x +
            acceleration.y * gravityNormalized.y +
            acceleration.z * gravityNormalized.z
        )

        if verticalAcceleration < prostrationThreshold {
            // Mouvement vers le bas détecté - potentiellement un sujud
            detectProstration()
        } else if verticalAcceleration > risingThreshold && currentPosition == .prostrating {
            // Mouvement vers le haut depuis la prosternation
            detectRising()
        }
    }

    private func detectProstration() {
        if currentPosition != .prostrating {
            let now = Date()
            if now.timeIntervalSince(positionStartTime) >= minPositionDuration {
                currentPosition = .prostrating
                positionStartTime = now
                print("🕌 Sujud détecté")
            }
        }
    }

    private func detectRising() {
        if currentPosition == .prostrating {
            let now = Date()
            if now.timeIntervalSince(positionStartTime) >= minPositionDuration {
                // Sujud complété
                sujudCount += 1
                print("✅ Sujud complété - Total: \(sujudCount)")

                // Vibrer selon le numéro de rakat
                onSujudCompleted?(currentRakat)

                // Après 2 sujuds, on passe à la rakat suivante
                if sujudCount >= 2 {
                    completeRakat()
                }

                currentPosition = .sitting
                positionStartTime = now
            }
        }
    }

    private func confirmPosition() {
        // Cette fonction est appelée quand le mouvement est stable
        // Peut être utilisée pour confirmer les positions
    }

    private func completeRakat() {
        print("🎉 Rakat \(currentRakat) complétée!")
        onRakatCompleted?(currentRakat)

        totalRakats += 1
        currentRakat += 1
        sujudCount = 0
        currentPosition = .sitting
    }

    func reset() {
        currentRakat = 1
        sujudCount = 0
        totalRakats = 0
        currentPosition = .standing
        lastPosition = .standing
        print("🔄 Compteur réinitialisé")
    }

    func startNewPrayer(rakats: Int = 4) {
        reset()
        print("🕌 Nouvelle prière commencée - \(rakats) rakats")
    }
}
