import Cocoa

/// Moves and resizes the frontmost window of any app. Each action has its own user-set shortcut.
enum WindowAction: String, CaseIterable, Identifiable {
    case leftHalf, rightHalf, topHalf, bottomHalf, fill

    var id: String { rawValue }

    var title: String {
        switch self {
        case .leftHalf: "Left half"
        case .rightHalf: "Right half"
        case .topHalf: "Top half"
        case .bottomHalf: "Bottom half"
        case .fill: "Fill screen"
        }
    }

    var symbol: String {
        switch self {
        case .leftHalf: "rectangle.lefthalf.filled"
        case .rightHalf: "rectangle.righthalf.filled"
        case .topHalf: "rectangle.tophalf.filled"
        case .bottomHalf: "rectangle.bottomhalf.filled"
        case .fill: "rectangle.fill"
        }
    }

    /// The window's frame for this action inside a screen's visible frame.
    /// Both rects use Accessibility coordinates: origin at the top-left of the main screen, y grows down.
    func frame(in visible: CGRect) -> CGRect {
        let v = visible.integral
        let halfWidth = (v.width / 2).rounded(.down)
        let halfHeight = (v.height / 2).rounded(.down)
        switch self {
        case .leftHalf: return CGRect(x: v.minX, y: v.minY, width: halfWidth, height: v.height)
        case .rightHalf: return CGRect(x: v.minX + halfWidth, y: v.minY, width: v.width - halfWidth, height: v.height)
        case .topHalf: return CGRect(x: v.minX, y: v.minY, width: v.width, height: halfHeight)
        case .bottomHalf: return CGRect(x: v.minX, y: v.minY + halfHeight, width: v.width, height: v.height - halfHeight)
        case .fill: return v
        }
    }

    /// Pressing a half again moves the window to the next screen in that direction, onto the half facing back.
    /// Fill moves to the next screen, left to right, wrapping around.
    var repeatPlacement: WindowAction {
        switch self {
        case .leftHalf: .rightHalf
        case .rightHalf: .leftHalf
        case .topHalf: .bottomHalf
        case .bottomHalf: .topHalf
        case .fill: .fill
        }
    }

    /// The screen to move to when this action is pressed again on `current`. Nil when there is none.
    static func nextScreen(after current: CGRect, among screens: [CGRect], for action: WindowAction) -> CGRect? {
        let others = screens.filter { $0 != current }
        // A screen counts as being to one side only if it lies entirely past that edge (screens never overlap).
        let slack: CGFloat = 2
        func verticalGap(_ s: CGRect) -> CGFloat { abs(s.midY - current.midY) }
        func horizontalGap(_ s: CGRect) -> CGFloat { abs(s.midX - current.midX) }
        switch action {
        case .leftHalf:
            return others.filter { $0.maxX <= current.minX + slack }
                .min { (current.minX - $0.maxX, verticalGap($0)) < (current.minX - $1.maxX, verticalGap($1)) }
        case .rightHalf:
            return others.filter { $0.minX >= current.maxX - slack }
                .min { ($0.minX - current.maxX, verticalGap($0)) < ($1.minX - current.maxX, verticalGap($1)) }
        case .topHalf:
            return others.filter { $0.maxY <= current.minY + slack }
                .min { (current.minY - $0.maxY, horizontalGap($0)) < (current.minY - $1.maxY, horizontalGap($1)) }
        case .bottomHalf:
            return others.filter { $0.minY >= current.maxY - slack }
                .min { ($0.minY - current.maxY, horizontalGap($0)) < ($1.minY - current.maxY, horizontalGap($1)) }
        case .fill:
            guard !others.isEmpty else { return nil }
            let sorted = screens.sorted { ($0.minX, $0.minY) < ($1.minX, $1.minY) }
            guard let index = sorted.firstIndex(of: current) else { return sorted.first }
            return sorted[(index + 1) % sorted.count]
        }
    }

    // MARK: Shortcut

    private var defaultsKey: String { "windowShortcut." + rawValue }

    /// Nil until the user records one; none are set by default.
    var shortcut: Shortcut? {
        guard let stored = UserDefaults.standard.dictionary(forKey: defaultsKey),
              let key = stored["key"] as? Int,
              let modifiers = stored["modifiers"] as? Int,
              let label = stored["label"] as? String
        else { return nil }
        return Shortcut(keyCode: Int64(key), modifiers: CGEventFlags(rawValue: UInt64(modifiers)), keyLabel: label)
    }

    func setShortcut(_ shortcut: Shortcut?) {
        guard let shortcut else {
            UserDefaults.standard.removeObject(forKey: defaultsKey)
            return
        }
        UserDefaults.standard.set(
            ["key": Int(shortcut.keyCode), "modifiers": Int(shortcut.modifiers.rawValue), "label": shortcut.keyLabel],
            forKey: defaultsKey
        )
    }

    /// Modifiers that count for window shortcuts. Unlike the switcher, Shift can be part of them.
    static let modifierMask: CGEventFlags = Shortcut.holdable.union(.maskShift)

    static func matching(keyCode: Int64, flags: CGEventFlags) -> WindowAction? {
        let modifiers = flags.intersection(modifierMask)
        return allCases.first { action in
            guard let shortcut = action.shortcut else { return false }
            return shortcut.keyCode == keyCode && shortcut.modifiers == modifiers
        }
    }
}

/// Moves the focused window of the frontmost app through the Accessibility API.
final class WindowMover {
    static let shared = WindowMover()

    /// The last frame Tabby gave a window, so pressing the same action again can move it on
    /// even when the app rounded the size (Terminal) or kept a minimum size.
    private var last: (window: CGWindowID, placement: WindowAction, frame: CGRect)?

    func perform(_ action: WindowAction) {
        guard AXIsProcessTrusted() else {
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(options)
            return
        }
        guard let app = NSWorkspace.shared.frontmostApplication,
              let window = focusedWindow(of: app.processIdentifier),
              !isFullScreen(window),
              let current = frame(of: window)
        else {
            NSSound.beep()
            return
        }

        let screens = Self.screens()
        guard let screen = Self.screen(containing: current, in: screens) else { return }
        let windowID = WindowSource.windowID(of: window)

        var placement = action
        var visible = screen.visible
        let alreadyThere = current.isClose(to: action.frame(in: screen.visible))
            || (last.map { $0.window == windowID && $0.placement == action && current.isClose(to: $0.frame) } ?? false)
        if alreadyThere {
            guard let next = WindowAction.nextScreen(after: screen.visible, among: screens.map(\.visible), for: action) else { return }
            placement = action.repeatPlacement
            visible = next
        }

        let target = placement.frame(in: visible)
        withEnhancedUIOff(app.processIdentifier) {
            setFrame(window, target)
            // Apps with a minimum size end up bigger than asked: slide them back inside the screen.
            // Some apps (Electron) apply the frame later and still report the old one; leave those alone.
            if let actual = frame(of: window), !actual.isClose(to: current),
               actual.width > target.width + 1 || actual.height > target.height + 1 {
                let x = max(visible.minX, min(target.minX, visible.maxX - actual.width))
                let y = max(visible.minY, min(target.minY, visible.maxY - actual.height))
                setPosition(window, CGPoint(x: x, y: y))
            }
        }

        if let windowID {
            let reported = frame(of: window)
            last = (windowID, placement, reported.flatMap { $0.isClose(to: current) ? nil : $0 } ?? target)
        }
    }

    // MARK: Screens

    struct Screen {
        let frame: CGRect
        let visible: CGRect
    }

    /// Every screen's frame and visible frame (without menu bar and Dock), in Accessibility coordinates.
    static func screens() -> [Screen] {
        let mainHeight = NSScreen.screens.first?.frame.maxY ?? 0
        func flip(_ r: CGRect) -> CGRect {
            CGRect(x: r.minX, y: mainHeight - r.maxY, width: r.width, height: r.height)
        }
        return NSScreen.screens.map { Screen(frame: flip($0.frame), visible: flip($0.visibleFrame)) }
    }

    /// The screen showing most of the window; falls back to the one under its centre, then the first.
    static func screen(containing window: CGRect, in screens: [Screen]) -> Screen? {
        func area(_ s: Screen) -> CGFloat {
            let overlap = s.frame.intersection(window)
            return overlap.isNull ? 0 : overlap.width * overlap.height
        }
        if let best = screens.max(by: { area($0) < area($1) }), area(best) > 0 { return best }
        let centre = CGPoint(x: window.midX, y: window.midY)
        return screens.first { $0.frame.contains(centre) } ?? screens.first
    }

    // MARK: Accessibility

    private func focusedWindow(of pid: pid_t) -> AXUIElement? {
        let app = AXUIElementCreateApplication(pid)
        for attribute in [kAXFocusedWindowAttribute, kAXMainWindowAttribute] {
            var value: CFTypeRef?
            if AXUIElementCopyAttributeValue(app, attribute as CFString, &value) == .success,
               let value, CFGetTypeID(value) == AXUIElementGetTypeID() {
                return (value as! AXUIElement)
            }
        }
        return nil
    }

    private func isFullScreen(_ window: AXUIElement) -> Bool {
        var value: CFTypeRef?
        return AXUIElementCopyAttributeValue(window, "AXFullScreen" as CFString, &value) == .success && value as? Bool == true
    }

    private func frame(of window: AXUIElement) -> CGRect? {
        var positionValue: CFTypeRef?
        var sizeValue: CFTypeRef?
        guard AXUIElementCopyAttributeValue(window, kAXPositionAttribute as CFString, &positionValue) == .success,
              AXUIElementCopyAttributeValue(window, kAXSizeAttribute as CFString, &sizeValue) == .success,
              let positionValue, let sizeValue,
              CFGetTypeID(positionValue) == AXValueGetTypeID(), CFGetTypeID(sizeValue) == AXValueGetTypeID()
        else { return nil }
        var position = CGPoint.zero
        var size = CGSize.zero
        guard AXValueGetValue(positionValue as! AXValue, .cgPoint, &position),
              AXValueGetValue(sizeValue as! AXValue, .cgSize, &size)
        else { return nil }
        return CGRect(origin: position, size: size)
    }

    /// Size, position, size: moving to another screen can clamp the first resize to the old screen.
    private func setFrame(_ window: AXUIElement, _ rect: CGRect) {
        setSize(window, rect.size)
        setPosition(window, rect.origin)
        setSize(window, rect.size)
    }

    private func setPosition(_ window: AXUIElement, _ point: CGPoint) {
        var point = point
        if let value = AXValueCreate(.cgPoint, &point) {
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, value)
        }
    }

    private func setSize(_ window: AXUIElement, _ size: CGSize) {
        var size = size
        if let value = AXValueCreate(.cgSize, &size) {
            AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, value)
        }
    }

    /// With AXEnhancedUserInterface on (set by some apps and assistive tools), apps animate
    /// frame changes and drop the second half of a size+position update. Turn it off meanwhile.
    private func withEnhancedUIOff(_ pid: pid_t, _ body: () -> Void) {
        let app = AXUIElementCreateApplication(pid)
        let attribute = "AXEnhancedUserInterface" as CFString
        var value: CFTypeRef?
        let enhanced = AXUIElementCopyAttributeValue(app, attribute, &value) == .success && value as? Bool == true
        if enhanced { AXUIElementSetAttributeValue(app, attribute, kCFBooleanFalse) }
        body()
        if enhanced { AXUIElementSetAttributeValue(app, attribute, kCFBooleanTrue) }
    }
}

extension CGRect {
    /// Equal within a couple of points, to absorb rounding by the app or the window server.
    func isClose(to other: CGRect, tolerance: CGFloat = 2) -> Bool {
        abs(minX - other.minX) <= tolerance && abs(minY - other.minY) <= tolerance
            && abs(width - other.width) <= tolerance && abs(height - other.height) <= tolerance
    }
}
