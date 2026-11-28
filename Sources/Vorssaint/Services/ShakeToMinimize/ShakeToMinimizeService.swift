// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Vorssaint

import AppKit
import ApplicationServices
import CoreGraphics

/// Shaking a window the way Aero Shake does it: drag a window back and forth
/// and every other window on that display drops into the Dock. The gesture is
/// read from the pointer; Accessibility is only needed to perform the
/// minimize, and nothing is remembered between gestures.
final class ShakeToMinimizeService {
    static let shared = ShakeToMinimizeService()

    private struct WindowTarget {
        let windowID: CGWindowID
        let pid: pid_t
        let frame: CGRect
        /// A content drag (file, text) leaves the window still but does move
        /// the pointer, so it is ruled out before the shake is judged.
        let dragPasteboardChangeCount: Int
    }

    private let workQueue = DispatchQueue(label: "com.vorssaint.shake-to-minimize",
                                          qos: .userInitiated)
    private var monitor: Any?
    private var detector = ShakeToMinimizeDetector()
    private var target: WindowTarget?

    private init() {}

    func syncWithPreferences() {
        let wanted = AppFeature.switcher.isAvailable
            && UserDefaults.standard.bool(forKey: DefaultsKey.shakeToMinimizeOthers)
            && Permissions.shared.accessibility
        if wanted { start() } else { stop() }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        detector.reset()
        target = nil
    }

    private func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .leftMouseDragged, .leftMouseUp]
        ) { [weak self] event in
            self?.handle(event)
        }
    }

    private func handle(_ event: NSEvent) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in self?.handle(event) }
            return
        }
        switch event.type {
        case .leftMouseDown:
            detector.reset()
            target = beginDrag(at: Self.quartzPoint(of: event))
        case .leftMouseUp:
            detector.reset()
            target = nil
        default:
            dragChanged(event)
        }
    }

    private func beginDrag(at point: CGPoint) -> WindowTarget? {
        guard let hit = Self.window(under: point) else { return nil }
        return WindowTarget(windowID: hit.windowID,
                            pid: hit.pid,
                            frame: hit.frame,
                            dragPasteboardChangeCount: NSPasteboard(name: .drag).changeCount)
    }

    private func dragChanged(_ event: NSEvent) {
        guard let target else { return }
        let point = Self.quartzPoint(of: event)
        // A drag carrying content belongs to the Shelf, not to this gesture.
        guard NSPasteboard(name: .drag).changeCount == target.dragPasteboardChangeCount else {
            self.target = nil
            detector.reset()
            return
        }
        guard detector.record(point: point, at: event.timestamp) else { return }
        // A shake only counts when the window itself followed the pointer.
        // Text selection and tab dragging shake the pointer with the window
        // standing still.
        guard let frame = Self.frame(of: target.windowID),
              hypot(frame.minX - target.frame.minX, frame.minY - target.frame.minY) > 6
        else {
            self.target = nil
            return
        }
        minimizeOthers(than: target, around: point)
    }

    private func minimizeOthers(than target: WindowTarget, around point: CGPoint) {
        guard let display = Self.displayBounds(containing: point) else { return }
        let ownPID = ProcessInfo.processInfo.processIdentifier
        let victims = Self.onScreenWindows().filter {
            $0.pid != ownPID
                && $0.windowID != target.windowID
                && display.contains($0.center)
        }
        guard !victims.isEmpty else { return }
        // AX answers one window at a time and an unresponsive app can hold its
        // call for a third of a second, so the Dock animation is never run on
        // the main thread.
        workQueue.async {
            for victim in victims {
                WindowActivator.setWindowMinimized(true,
                                                  windowID: victim.windowID,
                                                  pid: victim.pid)
            }
        }
    }

    // MARK: - Window server reads

    private struct Hit {
        let windowID: CGWindowID
        let pid: pid_t
        let frame: CGRect
        var center: CGPoint { CGPoint(x: frame.midX, y: frame.midY) }
    }

    private static func windowInfo() -> [[String: Any]] {
        CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                   kCGNullWindowID) as? [[String: Any]] ?? []
    }

    /// The frontmost ordinary window under the pointer: the one a title-bar
    /// drag would move. Panels, the desktop and our own windows are skipped.
    private static func window(under point: CGPoint) -> Hit? {
        let ownPID = ProcessInfo.processInfo.processIdentifier
        for info in windowInfo() {
            guard let hit = hit(from: info), hit.pid != ownPID,
                  hit.frame.contains(point) else { continue }
            return hit
        }
        return nil
    }

    private static func frame(of windowID: CGWindowID) -> CGRect? {
        windowInfo().lazy.compactMap(hit(from:)).first { $0.windowID == windowID }?.frame
    }

    private static func onScreenWindows() -> [Hit] {
        windowInfo().compactMap(hit(from:))
    }

    private static func hit(from info: [String: Any]) -> Hit? {
        guard let number = info[kCGWindowNumber as String] as? NSNumber,
              let owner = info[kCGWindowOwnerPID as String] as? NSNumber,
              let layer = info[kCGWindowLayer as String] as? NSNumber, layer.intValue == 0,
              let alpha = info[kCGWindowAlpha as String] as? NSNumber, alpha.doubleValue > 0.01,
              let bounds = info[kCGWindowBounds as String] as? NSDictionary,
              let frame = CGRect(dictionaryRepresentation: bounds as CFDictionary),
              frame.width >= 40, frame.height >= 40
        else { return nil }
        return Hit(windowID: number.uint32Value, pid: pid_t(owner.int32Value), frame: frame)
    }

    /// The display holding the pointer, in the window server's top-left
    /// coordinates. `CGWindowBounds` and `CGDisplayBounds` share that space.
    private static func displayBounds(containing point: CGPoint) -> CGRect? {
        var count: UInt32 = 0
        guard CGGetActiveDisplayList(0, nil, &count) == .success, count > 0 else { return nil }
        var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
        guard CGGetActiveDisplayList(count, &displays, &count) == .success else { return nil }
        return displays.prefix(Int(count)).lazy
            .map(CGDisplayBounds)
            .first { $0.contains(point) }
    }

    private static func quartzPoint(of event: NSEvent) -> CGPoint {
        if let point = event.cgEvent?.location { return point }
        let appKitPoint = NSEvent.mouseLocation
        return CGPoint(x: appKitPoint.x,
                       y: CGDisplayBounds(CGMainDisplayID()).height - appKitPoint.y)
    }
}
