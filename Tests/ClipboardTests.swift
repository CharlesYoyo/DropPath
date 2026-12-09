import AppKit

@main
enum ClipboardTests {
    static func main() {
        let input = NSPasteboard.withUniqueName()
        let output = NSPasteboard.withUniqueName()
        defer { input.releaseGlobally(); output.releaseGlobally() }

        let urls = [
            URL(fileURLWithPath: "/Users/example/中文 文件.txt"),
            URL(fileURLWithPath: "/Users/example/My Folder", isDirectory: true),
            URL(fileURLWithPath: "/tmp/100% # 'test'.txt")
        ]
        assert(input.writeObjects(urls as [NSURL]))
        let paths = PathPayload.paths(from: input)
        assert(paths == urls.map(\.path), "File paths must preserve spaces, Unicode, and punctuation")
        assert(PathPayload.copy(paths, to: output))
        assert(output.string(forType: .string) == urls.map(\.path).joined(separator: "\n"))

        input.clearContents()
        assert(input.writeObjects([URL(string: "https://example.com/file.txt")! as NSURL]))
        assert(PathPayload.paths(from: input).isEmpty, "Web URLs are not file paths")

        input.clearContents()
        input.setString("/tmp/ordinary-text.txt", forType: .string)
        assert(PathPayload.paths(from: input).isEmpty, "Plain text must not trigger a drop")
        let previous = output.string(forType: .string)
        assert(!PathPayload.copy([], to: output))
        assert(output.string(forType: .string) == previous, "Empty drops must preserve the clipboard")
        print("通过：文件、文件夹、多选、中文、空格、特殊字符、非文件输入和剪贴板保留。")
    }
}
