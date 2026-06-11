//
//  MotionManager.swift
//  Coopplans
//
//  Lightweight CoreMotion wrapper used for the tilt-parallax onboarding screen.
//  Falls back gracefully (stays at zero) when no gyroscope is available, e.g.
//  on the simulator.
//

import Foundation
import CoreMotion
import Combine

final class MotionManager: ObservableObject {
    private let manager = CMMotionManager()
    @Published var roll: Double = 0    // left/right tilt, radians
    @Published var pitch: Double = 0   // front/back tilt, radians

    var isAvailable: Bool { manager.isDeviceMotionAvailable }

    func start() {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self = self, let m = motion else { return }
            // clamp for a gentle parallax range
            self.roll = max(-0.6, min(0.6, m.attitude.roll))
            self.pitch = max(-0.6, min(0.6, m.attitude.pitch))
        }
    }

    func stop() {
        if manager.isDeviceMotionActive { manager.stopDeviceMotionUpdates() }
        roll = 0; pitch = 0
    }
}
