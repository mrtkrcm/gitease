/// Protocol for parsing git diff output
public protocol DiffParserProtocol: Sendable {
    /// Parse unified diff output into structured format
    /// - Parameter diffOutput: Raw git diff output (unified format)
    /// - Returns: Array of parsed diff files
    /// - Throws: DiffParserError if parsing fails
    func parse(_ diffOutput: String) throws -> [DiffFile]
}
