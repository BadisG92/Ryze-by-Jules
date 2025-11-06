//
//  MotionManager.swift
//  Ryze by Jules
//
//  Manages device motion detection using CoreMotion
//

import Foundation
import CoreMotion

class MotionManager: ObservableObject {
    private let motionManager = CMMotionManager()
    private let queue = OperationQueue()

    @Published var isMonitoring = false
    @Published var currentAcceleration: (x: Double, y: Double, z: Double) = (0, 0, 0)
    @Published var currentGravity: (x: Double, y: Double, z: Double) = (0, -1, 0)

    // Callback pour les changements de mouvement (fournit accélération ET gravité)
    var onMotionUpdate: ((CMAcceleration, CMAcceleration) -> Void)?

    init() {
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInteractive
    }

    func startMonitoring() {
        guard motionManager.isDeviceMotionAvailable else {
            print("⚠️ Device motion not available")
            return
        }

        motionManager.deviceMotionUpdateInterval = 0.1 // 10 fois par seconde
        motionManager.startDeviceMotionUpdates(to: queue) { [weak self] (motion, error) in
            guard let self = self, let motion = motion else { return }

            let acceleration = motion.userAcceleration
            let gravity = motion.gravity

            DispatchQueue.main.async {
                self.currentAcceleration = (
                    x: acceleration.x,
                    y: acceleration.y,
                    z: acceleration.z
                )
                self.currentGravity = (
                    x: gravity.x,
                    y: gravity.y,
                    z: gravity.z
                )
                self.onMotionUpdate?(acceleration, gravity)
            }
        }

        isMonitoring = true
        print("✅ Motion monitoring started")
    }

    func stopMonitoring() {
        motionManager.stopDeviceMotionUpdates()
        isMonitoring = false
        print("🛑 Motion monitoring stopped")
    }

    deinit {
        stopMonitoring()
    }
}
