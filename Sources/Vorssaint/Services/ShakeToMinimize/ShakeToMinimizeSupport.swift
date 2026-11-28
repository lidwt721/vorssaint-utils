// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CoreGraphics
import Foundation

/// Aero Shake, kept pure: a drag that reverses direction several times in a
/// short window, without actually travelling across the screen. The numbers
/// follow the Shelf's proven shake-to-open gesture; the drift limit is this
/// feature's own, because dragging a window to the other side of the display
/// also reverses a few times and must not minimize anything.
struct ShakeToMinimizeDetector {
    /// How far back a sample still counts.
    static let sampleLifetime: TimeInterval = 0.5
    static let minimumSamples = 5
    /// Direction changes needed, at `stepThreshold` per step.
    static let minimumReversals = 3
    /// Total back-and-forth distance, counted with signs dropped.
    static let minimumTravel: CGFloat = 220
    /// One direction change has to move at least this far.
    static let stepThreshold: CGFloat = 6
    /// Net displacement allowed between the oldest and newest sample.
    static let maximumDrift: CGFloat = 150
    /// Two gestures this close together are one gesture.
    static let cooldown: TimeInterval = 1.0

    private var samples: [(time: TimeInterval, point: CGPoint)] = []
    private var lastTriggerTime = -TimeInterval.greatestFiniteMagnitude

    mutating func reset() {
        samples.removeAll()
    }

    /// Returns true once for a gesture, then stays quiet for the cooldown.
    mutating func record(point: CGPoint, at time: TimeInterval) -> Bool {
        samples.append((time, point))
        samples.removeAll { time - $0.time > Self.sampleLifetime }
        guard samples.count >= Self.minimumSamples,
              time - lastTriggerTime >= Self.cooldown,
              Self.isShake(samples, along: \.x) || Self.isShake(samples, along: \.y)
        else { return false }
        lastTriggerTime = time
        samples.removeAll()
        return true
    }

    static func isShake(_ samples: [(time: TimeInterval, point: CGPoint)],
                        along axis: KeyPath<CGPoint, CGFloat>) -> Bool {
        guard let first = samples.first, let last = samples.last else { return false }
        var reversals = 0
        var travel: CGFloat = 0
        var lastDirection = 0
        for index in 1..<samples.count {
            let delta = samples[index].point[keyPath: axis]
                - samples[index - 1].point[keyPath: axis]
            travel += abs(delta)
            let direction = delta > stepThreshold ? 1 : (delta < -stepThreshold ? -1 : 0)
            if direction != 0 {
                if lastDirection != 0, direction != lastDirection { reversals += 1 }
                lastDirection = direction
            }
        }
        let drift = abs(last.point[keyPath: axis] - first.point[keyPath: axis])
        return reversals >= minimumReversals && travel > minimumTravel && drift <= maximumDrift
    }
}
