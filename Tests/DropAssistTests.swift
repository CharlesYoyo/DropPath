import Foundation
import CoreGraphics

@main
enum DropAssistTests {
    static func main() {
        var state = FileDragState(changeCount: 10)
        state.update(changeCount: 10, mouseDown: true, hasFiles: { true })
        assert(!state.isActive, "A click must not reuse stale file URLs")
        state.update(changeCount: 11, mouseDown: true, hasFiles: { true })
        assert(state.isActive, "A new Finder file drag should activate the target")
        state.update(changeCount: 11, mouseDown: true, hasFiles: { fatalError("Unchanged drag must not reread URLs") })
        assert(state.isActive)
        state.update(changeCount: 11, mouseDown: false, hasFiles: { true })
        assert(!state.isActive, "Mouse-up must finish the drag")
        state.update(changeCount: 11, mouseDown: true, hasFiles: { true })
        assert(!state.isActive, "Next click must not revive the completed drag")
        state.update(changeCount: 12, mouseDown: true, hasFiles: { false })
        assert(!state.isActive, "Text and web links must not activate the file target")
        state.update(changeCount: 13, mouseDown: false, hasFiles: { true })
        state.update(changeCount: 13, mouseDown: true, hasFiles: { true })
        assert(!state.isActive, "Pasteboard changes while idle must not trigger a later click")
        state.update(changeCount: 14, mouseDown: true, hasFiles: { true })
        assert(state.isActive, "A subsequent fresh file drag must still work")

        for screen in [CGRect(x: 0, y: 0, width: 1440, height: 875),
                       CGRect(x: -1920, y: 120, width: 1920, height: 1055),
                       CGRect(x: 1440, y: -900, width: 1600, height: 875)] {
            for anchor in [screen.minX, screen.midX, screen.maxX] {
                let target = DropAssistLayout.frame(in: screen, anchorX: anchor)
                assert(screen.contains(target), "Target must remain in the intended display")
                assert(screen.maxY - target.maxY == 64, "Keep the destination below the screen edge")
                assert(target.width == 280 && target.height == 112)
            }
        }
        print("通过：拖拽识别、旧数据防误触、普通点击、非文件拖拽、多屏定位和顶边间距。")
    }
}
