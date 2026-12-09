import Foundation
import CoreGraphics

/// A drag pasteboard retains old file URLs after mouse-up. Only a new write while
/// the button is held can start another file drag; clicks must not reuse old data.
struct FileDragState {
    private var changeCount: Int
    private(set) var isActive = false

    init(changeCount: Int) { self.changeCount = changeCount }

    mutating func update(changeCount: Int, mouseDown: Bool, hasFiles: () -> Bool) {
        defer { self.changeCount = changeCount }
        guard mouseDown else { isActive = false; return }
        if changeCount != self.changeCount { isActive = hasFiles() }
    }
}

enum DropAssistLayout {
    static func frame(in visibleFrame: CGRect, anchorX: CGFloat) -> CGRect {
        let size = CGSize(width: 280, height: 112)
        let x = min(max(anchorX - size.width / 2, visibleFrame.minX + 20),
                    visibleFrame.maxX - size.width - 20)
        return CGRect(x: x, y: visibleFrame.maxY - 64 - size.height,
                      width: size.width, height: size.height)
    }
}
