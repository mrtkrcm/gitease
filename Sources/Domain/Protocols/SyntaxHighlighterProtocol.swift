import Foundation

/// Protocol for syntax highlighting code
public protocol SyntaxHighlighterProtocol: Sendable {
    /// Highlight code and return attributed string
    /// - Parameters:
    ///   - code: The source code to highlight
    ///   - language: Programming language identifier (e.g., "swift", "python")
    /// - Returns: An attributed string with syntax highlighting applied
    func highlight(
        code: String,
        language: String
    ) async -> NSAttributedString
}
