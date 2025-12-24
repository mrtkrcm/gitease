import Foundation
import Highlightr
import AppKit
import Domain

/// Syntax highlighter using Highlightr library
/// Refactored to an actor for thread safety and to reuse the Highlightr instance
public actor SyntaxHighlighter: SyntaxHighlighterProtocol {
    private let theme: String
    private let highlightr: Highlightr?

    public init(theme: String = "github") {
        self.theme = theme
        self.highlightr = Highlightr()
        self.highlightr?.setTheme(to: theme)
    }

    public func highlight(code: String, language: String) -> NSAttributedString {
        guard let highlightr = highlightr else {
            return NSAttributedString(string: code)
        }

        return highlightr.highlight(code, as: language) ??
            NSAttributedString(string: code)
    }
}

// NSAttributedString is immutable and safe to send across actors for our usage
extension NSAttributedString: @unchecked @retroactive Sendable {}

/// Language detector based on file extension
public struct LanguageDetector: Sendable {
    public init() {}

    /// Detect language from file path
    public func detectLanguage(from filePath: String) -> String {
        let ext = (filePath as NSString).pathExtension.lowercased()

        switch ext {
        case "swift": return "swift"
        case "m", "mm": return "objectivec"
        case "c", "h": return "c"
        case "cpp", "cc", "cxx", "hpp": return "cpp"
        case "js", "mjs": return "javascript"
        case "ts": return "typescript"
        case "tsx": return "tsx"
        case "jsx": return "jsx"
        case "py": return "python"
        case "rb": return "ruby"
        case "go": return "go"
        case "rs": return "rust"
        case "java": return "java"
        case "kt", "kts": return "kotlin"
        case "php": return "php"
        case "css": return "css"
        case "scss", "sass": return "scss"
        case "html", "htm": return "html"
        case "xml": return "xml"
        case "json": return "json"
        case "yaml", "yml": return "yaml"
        case "toml": return "toml"
        case "md", "markdown": return "markdown"
        case "sh", "bash", "zsh": return "bash"
        case "sql": return "sql"
        case "r": return "r"
        case "dockerfile": return "dockerfile"
        default: return "plaintext"
        }
    }
}
