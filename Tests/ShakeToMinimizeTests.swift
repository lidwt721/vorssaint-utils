// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import CoreGraphics
import Foundation

enum ShakeToMinimizeTests {
    private static func feed(_ detector: inout ShakeToMinimizeDetector,
                             xs: [CGFloat],
                             start: TimeInterval = 10,
                             step: TimeInterval = 0.05) -> [Bool] {
        xs.enumerated().map { index, x in
            detector.record(point: CGPoint(x: x, y: 0), at: start + Double(index) * step)
        }
    }

    static func run(_ suite: TestSuite) {
        suite.run("shake-to-minimize") {
            var detector = ShakeToMinimizeDetector()
            let triggered = feed(&detector, xs: [0, 100, 0, 100, 0])
            suite.expect(triggered.last == true, "a back-and-forth drag triggers once")
            suite.expect(triggered.filter { $0 }.count == 1, "only the final sample fires")

            var straight = ShakeToMinimizeDetector()
            suite.expect(feed(&straight, xs: [0, 100, 200, 300, 400, 500]).allSatisfy { !$0 },
                         "dragging in one direction never fires")

            var jitter = ShakeToMinimizeDetector()
            suite.expect(feed(&jitter, xs: [0, 10, 0, 10, 0]).allSatisfy { !$0 },
                         "a small jitter stays below the travel floor")

            var travelling = ShakeToMinimizeDetector()
            suite.expect(feed(&travelling, xs: [0, 200, 0, 200, 400, 200]).allSatisfy { !$0 },
                         "a drag that keeps drifting across the screen never fires")

            var vertical = ShakeToMinimizeDetector()
            let verticalPoints = [0, 100, 0, 100, 0].map { CGPoint(x: 0, y: $0) }
            var verticalTriggered = false
            for (index, point) in verticalPoints.enumerated() {
                verticalTriggered = vertical.record(point: point, at: 10 + Double(index) * 0.05)
            }
            suite.expect(verticalTriggered, "a vertical shake fires as well")

            var cooling = ShakeToMinimizeDetector()
            _ = feed(&cooling, xs: [0, 100, 0, 100, 0], start: 10)
            suite.expect(feed(&cooling, xs: [0, 100, 0, 100, 0], start: 10.3).allSatisfy { !$0 },
                         "a second shake inside the cooldown stays quiet")
            suite.expect(feed(&cooling, xs: [0, 100, 0, 100, 0], start: 11.2).last == true,
                         "the next shake after the cooldown fires again")

            var stale = ShakeToMinimizeDetector()
            _ = stale.record(point: .zero, at: 10)
            _ = stale.record(point: CGPoint(x: 100, y: 0), at: 10.1)
            let afterPause = [0, 100, 0].enumerated().map { index, x in
                stale.record(point: CGPoint(x: x, y: 0), at: 11 + Double(index) * 0.05)
            }
            suite.expect(afterPause.allSatisfy { !$0 },
                         "samples older than the 0.5s window are forgotten")
        }
    }
}
