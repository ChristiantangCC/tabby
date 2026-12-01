import CoreGraphics
import Testing
@testable import Tabby

@Suite("Window snapping")
struct WindowSnapTests {
    // A 1512×982 laptop screen with a 33 pt menu bar, in Accessibility coordinates (y down).
    let visible = CGRect(x: 0, y: 33, width: 1512, height: 949)

    @Test func halvesSplitTheVisibleFrame() {
        #expect(WindowAction.leftHalf.frame(in: visible) == CGRect(x: 0, y: 33, width: 756, height: 949))
        #expect(WindowAction.rightHalf.frame(in: visible) == CGRect(x: 756, y: 33, width: 756, height: 949))
        #expect(WindowAction.topHalf.frame(in: visible) == CGRect(x: 0, y: 33, width: 1512, height: 474))
        #expect(WindowAction.bottomHalf.frame(in: visible) == CGRect(x: 0, y: 507, width: 1512, height: 475))
    }

    @Test func fillIsTheWholeVisibleFrame() {
        #expect(WindowAction.fill.frame(in: visible) == visible)
    }

    @Test("Odd sizes leave no gap between halves")
    func oddSizesTile() {
        let odd = CGRect(x: -1001, y: 25, width: 1001, height: 777)
        let left = WindowAction.leftHalf.frame(in: odd)
        let right = WindowAction.rightHalf.frame(in: odd)
        #expect(left.maxX == right.minX)
        #expect(left.width + right.width == odd.width)
        let top = WindowAction.topHalf.frame(in: odd)
        let bottom = WindowAction.bottomHalf.frame(in: odd)
        #expect(top.maxY == bottom.minY)
        #expect(top.height + bottom.height == odd.height)
    }

    // External monitor on the left, laptop in the middle, another above the laptop.
    let left = CGRect(x: -2560, y: -400, width: 2560, height: 1415)
    let laptop = CGRect(x: 0, y: 33, width: 1512, height: 949)
    let above = CGRect(x: 0, y: -1080, width: 1920, height: 1055)
    var screens: [CGRect] { [laptop, left, above] }

    @Test func repeatedHalvesMoveTowardsTheirSide() {
        #expect(WindowAction.nextScreen(after: laptop, among: screens, for: .leftHalf) == left)
        #expect(WindowAction.nextScreen(after: laptop, among: screens, for: .rightHalf) == nil)
        #expect(WindowAction.nextScreen(after: laptop, among: screens, for: .topHalf) == above)
        #expect(WindowAction.nextScreen(after: laptop, among: screens, for: .bottomHalf) == nil)
        #expect(WindowAction.nextScreen(after: left, among: screens, for: .rightHalf) != nil)
    }

    @Test func repeatedHalvesLandOnTheFacingHalf() {
        #expect(WindowAction.leftHalf.repeatPlacement == .rightHalf)
        #expect(WindowAction.rightHalf.repeatPlacement == .leftHalf)
        #expect(WindowAction.topHalf.repeatPlacement == .bottomHalf)
        #expect(WindowAction.bottomHalf.repeatPlacement == .topHalf)
    }

    @Test func repeatedFillCyclesLeftToRight() {
        let order = [left, laptop, above].sorted { ($0.minX, $0.minY) < ($1.minX, $1.minY) }
        #expect(WindowAction.nextScreen(after: order[0], among: screens, for: .fill) == order[1])
        #expect(WindowAction.nextScreen(after: order[2], among: screens, for: .fill) == order[0])
        #expect(WindowAction.nextScreen(after: laptop, among: [laptop], for: .fill) == nil)
    }

    @Test func windowIsOnTheScreenShowingMostOfIt() {
        let screens = [
            WindowMover.Screen(frame: CGRect(x: 0, y: 0, width: 1512, height: 982), visible: laptop),
            WindowMover.Screen(frame: CGRect(x: -2560, y: -400, width: 2560, height: 1440), visible: left),
        ]
        let mostlyLeft = CGRect(x: -900, y: 100, width: 1000, height: 600)
        #expect(WindowMover.screen(containing: mostlyLeft, in: screens)?.visible == left)
        let offScreen = CGRect(x: 5000, y: 5000, width: 100, height: 100)
        #expect(WindowMover.screen(containing: offScreen, in: screens)?.visible == laptop)
    }

    @Test func windowShortcutsShowShiftInMacOSOrder() {
        let shortcut = Shortcut(keyCode: 123, modifiers: [.maskCommand, .maskShift, .maskControl], keyLabel: "←")
        #expect(shortcut.display == ["⌃", "⇧", "⌘", "←"])
    }
}
