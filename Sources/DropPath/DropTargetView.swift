import AppKit

final class DropTargetView: NSView {
    enum Style { case menuBar, floating }
    private let style: Style
    var onDrop: (([String]) -> Bool)?
    var onClick: (() -> Void)?
    private var isDragOver = false
    private var feedback: Bool?
    private var resetFeedback: DispatchWorkItem?

    init(frame frameRect: NSRect, style: Style = .menuBar) {
        self.style = style
        super.init(frame: frameRect)
        registerForDraggedTypes([.fileURL])
        toolTip = L("tooltip.default")
        setAccessibilityElement(true)
        setAccessibilityRole(.button)
        setAccessibilityLabel(L("ax.label"))
        setAccessibilityHelp(L("ax.help"))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        if style == .floating {
            drawFloatingTarget()
            return
        }
        if isDragOver {
            NSColor.selectedContentBackgroundColor.setFill()
            NSBezierPath(roundedRect: bounds.insetBy(dx: 2, dy: 2), xRadius: 5, yRadius: 5).fill()
        }
        let symbol: String
        switch feedback {
        case true: symbol = "checkmark"
        case false: symbol = "exclamationmark.triangle"
        case nil: symbol = isDragOver ? "arrow.down.doc.fill" : "arrow.down.doc"
        }
        let color: NSColor = isDragOver ? .alternateSelectedControlTextColor : .labelColor
        let configuration = NSImage.SymbolConfiguration(pointSize: 16, weight: .medium)
            .applying(NSImage.SymbolConfiguration(paletteColors: [color]))
        if let image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)?
            .withSymbolConfiguration(configuration) {
            let size = image.size
            image.draw(in: NSRect(x: (bounds.width - size.width) / 2,
                                 y: (bounds.height - size.height) / 2,
                                 width: size.width, height: size.height))
        }
    }

    private func drawFloatingTarget() {
        let rect = bounds.insetBy(dx: 2, dy: 2)
        let outline = NSBezierPath(roundedRect: rect, xRadius: 16, yRadius: 16)
        if isDragOver {
            NSColor.controlAccentColor.withAlphaComponent(0.16).setFill()
            outline.fill()
        }
        (isDragOver ? NSColor.controlAccentColor : NSColor.separatorColor).setStroke()
        outline.lineWidth = isDragOver ? 2 : 1
        outline.stroke()

        let title: String
        let subtitle: String
        switch feedback {
        case true:
            title = L("zone.copied.title")
            subtitle = L("zone.copied.subtitle")
        case false:
            title = L("zone.failed.title")
            subtitle = L("zone.failed.subtitle")
        case nil:
            title = isDragOver ? L("zone.release.title") : L("zone.idle.title")
            subtitle = L("zone.subtitle")
        }
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        for (text, y, font, color) in [
            (title, CGFloat(57), NSFont.systemFont(ofSize: 17, weight: .semibold), NSColor.labelColor),
            (subtitle, CGFloat(29), NSFont.systemFont(ofSize: 12), NSColor.secondaryLabelColor)
        ] {
            (text as NSString).draw(in: NSRect(x: 12, y: y, width: bounds.width - 24, height: 24),
                                   withAttributes: [.font: font, .foregroundColor: color, .paragraphStyle: paragraph])
        }
    }

    func resetAppearance() {
        resetFeedback?.cancel()
        feedback = nil
        clearDrag()
    }

    override func mouseDown(with event: NSEvent) { onClick?() }
    override func rightMouseDown(with event: NSEvent) { onClick?() }
    override func accessibilityPerformPress() -> Bool { onClick?(); return true }

    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        updateDrag(sender)
    }

    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        updateDrag(sender)
    }

    private func updateDrag(_ sender: NSDraggingInfo) -> NSDragOperation {
        isDragOver = !PathPayload.paths(from: sender.draggingPasteboard).isEmpty
        needsDisplay = true
        return isDragOver ? .copy : []
    }

    override func draggingExited(_ sender: NSDraggingInfo?) { clearDrag() }
    override func draggingEnded(_ sender: NSDraggingInfo) { clearDrag() }

    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        !PathPayload.paths(from: sender.draggingPasteboard).isEmpty
    }

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        let paths = PathPayload.paths(from: sender.draggingPasteboard)
        guard !paths.isEmpty else { clearDrag(); return false }
        let success = onDrop?(paths) ?? false
        clearDrag()
        showFeedback(success: success, count: paths.count)
        return success
    }

    private func clearDrag() { isDragOver = false; needsDisplay = true }

    private func showFeedback(success: Bool, count: Int) {
        resetFeedback?.cancel()
        feedback = success
        toolTip = success ? (count == 1 ? L("feedback.copied.one") : L("feedback.copied.many", count)) : L("feedback.failed")
        setAccessibilityValue(toolTip)
        needsDisplay = true
        let work = DispatchWorkItem { [weak self] in
            self?.feedback = nil
            self?.toolTip = L("tooltip.default")
            self?.needsDisplay = true
        }
        resetFeedback = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8, execute: work)
    }
}
