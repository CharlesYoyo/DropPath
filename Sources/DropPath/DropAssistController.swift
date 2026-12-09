import AppKit

/// Watches only the drag pasteboard and mouse-button state. No event tap or
/// Accessibility permission is needed, and the ordinary clipboard is not read.
final class DropAssistController {
    var onDrop: (([String]) -> Bool)?
    var statusButtonFrame: (() -> NSRect?)?

    var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "dropAssistEnabled") }
        set {
            UserDefaults.standard.set(newValue, forKey: "dropAssistEnabled")
            if newValue { start() } else { stop() }
        }
    }

    private let pasteboard = NSPasteboard(name: .drag)
    private var dragState: FileDragState
    private var timer: Timer?
    private let panel: NSPanel
    private let target: DropTargetView
    private var hideWork: DispatchWorkItem?
    private var feedbackUntil = Date.distantPast

    init() {
        UserDefaults.standard.register(defaults: ["dropAssistEnabled": true])
        dragState = FileDragState(changeCount: pasteboard.changeCount)
        let rect = NSRect(x: 0, y: 0, width: 280, height: 112)
        panel = NSPanel(contentRect: rect, styleMask: [.borderless, .nonactivatingPanel],
                        backing: .buffered, defer: false)
        panel.level = .floating
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isReleasedWhenClosed = false
        panel.animationBehavior = .none

        let background = NSVisualEffectView(frame: rect)
        background.material = .hudWindow
        background.blendingMode = .behindWindow
        background.state = .active
        background.wantsLayer = true
        background.layer?.cornerRadius = 16
        background.layer?.masksToBounds = true
        panel.contentView = background
        target = DropTargetView(frame: rect, style: .floating)
        background.addSubview(target)
        target.onDrop = { [weak self] paths in
            guard let self else { return false }
            let success = self.onDrop?(paths) ?? false
            self.feedbackUntil = Date().addingTimeInterval(1.2)
            self.scheduleHide(after: 1.2, replace: true)
            return success
        }
    }

    func start() {
        guard isEnabled, timer == nil else { return }
        dragState = FileDragState(changeCount: pasteboard.changeCount)
        let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in self?.pollDrag() }
        timer.tolerance = 0.025
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        hideWork?.cancel()
        hideWork = nil
        panel.orderOut(nil)
    }

    private func pollDrag() {
        let wasActive = dragState.isActive
        dragState.update(changeCount: pasteboard.changeCount,
                         mouseDown: NSEvent.pressedMouseButtons & 1 != 0,
                         hasFiles: { !PathPayload.paths(from: pasteboard).isEmpty })
        // Leave the destination alive briefly after mouse-up so AppKit can
        // deliver performDragOperation before the panel is dismissed.
        guard dragState.isActive else {
            if panel.isVisible && Date() >= feedbackUntil { scheduleHide(after: 0.25) }
            return
        }
        if !wasActive {
            feedbackUntil = .distantPast
            target.resetAppearance()
        }
        guard Date() >= feedbackUntil else { return }
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) else { return }
        // Show before reaching the Mission Control trigger at the top edge.
        let distanceFromTop = screen.visibleFrame.maxY - mouse.y
        guard distanceFromTop < 340 else {
            scheduleHide(after: 0.25)
            return
        }
        hideWork?.cancel()
        hideWork = nil
        let buttonFrame = statusButtonFrame?()
        let anchorX: CGFloat
        if let buttonFrame, screen.frame.contains(NSPoint(x: buttonFrame.midX, y: buttonFrame.midY)) {
            anchorX = buttonFrame.midX
        } else {
            anchorX = screen.visibleFrame.maxX - 170
        }
        let frame = DropAssistLayout.frame(in: screen.visibleFrame, anchorX: anchorX)
        if panel.frame != frame { panel.setFrame(frame, display: true) }
        if !panel.isVisible { panel.orderFrontRegardless() }
    }

    private func scheduleHide(after delay: TimeInterval, replace: Bool = false) {
        guard replace || hideWork == nil else { return }
        hideWork?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.panel.orderOut(nil)
            self?.hideWork = nil
        }
        hideWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: work)
    }
}
