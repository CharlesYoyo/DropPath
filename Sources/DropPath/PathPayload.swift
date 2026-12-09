import AppKit

enum PathPayload {
    /// Read file URLs rather than their encoded URL strings, preserving spaces and Unicode.
    static func paths(from pasteboard: NSPasteboard) -> [String] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        guard let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL] else {
            return []
        }
        return urls.filter(\.isFileURL).map(\.path)
    }

    @discardableResult
    static func copy(_ paths: [String], to pasteboard: NSPasteboard) -> Bool {
        guard !paths.isEmpty else { return false }
        pasteboard.clearContents()
        return pasteboard.setString(paths.joined(separator: "\n"), forType: .string)
    }
}
