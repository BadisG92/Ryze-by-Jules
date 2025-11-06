//
//  ContentView.swift
//  Ryze by Jules
//
//  Main user interface for the Prayer Rakat Counter
//

import SwiftUI

struct ContentView: View {
    @StateObject private var motionManager = MotionManager()
    @StateObject private var rakatCounter = RakatCounter()

    @State private var isPrayerActive = false
    @State private var selectedPrayerRakats = 4

    let prayerTypes = [
        ("Fajr", 2),
        ("Dhuhr", 4),
        ("Asr", 4),
        ("Maghrib", 3),
        ("Isha", 4)
    ]

    var body: some View {
        ZStack {
            // Gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.1, green: 0.2, blue: 0.4),
                    Color(red: 0.2, green: 0.3, blue: 0.5)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                // Header
                Text("Ryze by Jules")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.top, 40)

                Text("Prayer Rakat Counter")
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))

                Spacer()

                if isPrayerActive {
                    // Active Prayer View
                    VStack(spacing: 40) {
                        // Current Rakat Display
                        VStack(spacing: 10) {
                            Text("Rakat")
                                .font(.system(size: 24, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))

                            Text("\(rakatCounter.currentRakat)")
                                .font(.system(size: 120, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .shadow(color: .white.opacity(0.5), radius: 20)
                        }

                        // Sujud Count
                        HStack(spacing: 30) {
                            VStack {
                                Text("Sujuds")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("\(rakatCounter.sujudCount)/2")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                            }

                            VStack {
                                Text("Total Rakats")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white.opacity(0.7))
                                Text("\(rakatCounter.totalRakats)")
                                    .font(.system(size: 32, weight: .bold))
                                    .foregroundColor(.white)
                            }
                        }

                        // Position Indicator
                        Text(positionText)
                            .font(.system(size: 20, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.9))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.white.opacity(0.2))
                            )

                        // Motion Debug Info
                        VStack(spacing: 5) {
                            Text("Motion: \(String(format: "%.2f", motionManager.currentAcceleration.x)), \(String(format: "%.2f", motionManager.currentAcceleration.y)), \(String(format: "%.2f", motionManager.currentAcceleration.z))")
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundColor(.white.opacity(0.5))
                        }
                    }

                    Spacer()

                    // Stop Button
                    Button(action: stopPrayer) {
                        HStack {
                            Image(systemName: "stop.fill")
                            Text("Terminer la prière")
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.red.opacity(0.8))
                        )
                        .shadow(color: .red.opacity(0.5), radius: 10)
                    }
                    .padding(.horizontal, 30)

                } else {
                    // Prayer Selection View
                    VStack(spacing: 30) {
                        Text("Sélectionnez votre prière")
                            .font(.system(size: 24, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)

                        VStack(spacing: 15) {
                            ForEach(prayerTypes, id: \.0) { prayer in
                                Button(action: {
                                    selectedPrayerRakats = prayer.1
                                    startPrayer()
                                }) {
                                    HStack {
                                        Text(prayer.0)
                                            .font(.system(size: 20, weight: .semibold, design: .rounded))
                                        Spacer()
                                        Text("\(prayer.1) rakats")
                                            .font(.system(size: 18, weight: .medium, design: .rounded))
                                            .opacity(0.8)
                                    }
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.white.opacity(0.2))
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 30)

                        Text("L'application détectera automatiquement vos mouvements et vibrera à chaque fin de sujud.")
                            .font(.system(size: 14, weight: .regular, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                }

                Spacer()
            }
        }
        .onAppear {
            setupCallbacks()
        }
    }

    private var positionText: String {
        switch rakatCounter.currentPosition {
        case .standing:
            return "🧍 Debout"
        case .bowing:
            return "🙇 Incliné (Ruku)"
        case .prostrating:
            return "🕌 Prosternation (Sujud)"
        case .sitting:
            return "🪑 Assis"
        }
    }

    private func setupCallbacks() {
        // Configurer le callback pour les mises à jour de mouvement
        motionManager.onMotionUpdate = { acceleration, gravity in
            rakatCounter.processMotion(acceleration: acceleration, gravity: gravity)
        }

        // Configurer le callback pour les sujuds complétés
        rakatCounter.onSujudCompleted = { rakatNumber in
            HapticManager.shared.vibrateForRakat(rakatNumber)
        }

        // Configurer le callback pour les rakats complétées
        rakatCounter.onRakatCompleted = { rakatNumber in
            HapticManager.shared.vibrateSuccess()
        }
    }

    private func startPrayer() {
        isPrayerActive = true
        rakatCounter.startNewPrayer(rakats: selectedPrayerRakats)
        motionManager.startMonitoring()
        HapticManager.shared.vibrateOnce(style: .medium)
    }

    private func stopPrayer() {
        isPrayerActive = false
        motionManager.stopMonitoring()
        rakatCounter.reset()
        HapticManager.shared.vibrateOnce(style: .light)
    }
}

#Preview {
    ContentView()
}
