import Foundation
import Highlightr
import AppKit
import Domain

/// Syntax highlighter using Highlightr library
public struct SyntaxHighlighter: SyntaxHighlighterProtocol, Sendable {
    private let theme: String

    public init(theme: String = "github") {
        self.theme = theme
    }

    public func highlight(code: String, language: String) -> NSAttributedString {
        // Create highlightr instance per call for thread safety
        let highlightr = Highlightr()!
        highlightr.setTheme(to: theme)

        return highlightr.highlight(code, as: language) ??
            NSAttributedString(string: code)
    }
}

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
