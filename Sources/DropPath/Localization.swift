import Foundation

/// Looks up a key in Resources/<language>.lproj/Localizable.strings. The system
/// picks the language, so the per-app setting in System Settings is respected.
func L(_ key: String, _ arguments: CVarArg...) -> String {
    let format = Bundle.main.localizedString(forKey: key, value: nil, table: nil)
    return arguments.isEmpty ? format : String(format: format, locale: .current, arguments: arguments)
}
