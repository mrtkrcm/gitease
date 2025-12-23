import Foundation

/// Errors that can occur during diff parsing
public enum DiffParserError: Error, LocalizedError, Sendable {
    case invalidDiffFormat(line: String)
    case invalidHunkHeader(header: String)
    case unexpectedEndOfFile

    public var errorDescription: String? {
        switch self {
        case .invalidDiffFormat(let line):
            "Invalid diff format at line: \(line)"
        case .invalidHunkHeader(let header):
            "Could not parse hunk header: \(header)"
        case .unexpectedEndOfFile:
            "Unexpected end of file while parsing diff"
        }
    }
}
