/// Protocol for executing shell commands (implemented by Data layer)
public protocol ProcessExecutorProtocol: Sendable {
    /// Execute a shell command and return stdout
    /// - Parameters:
    ///   - command: The command to execute (e.g., "git")
    ///   - arguments: Command arguments
    ///   - workingDirectory: Optional working directory path
    /// - Returns: The command's stdout output
    /// - Throws: ProcessExecutorError if command fails
    func execute(
        command: String,
        arguments: [String],
        workingDirectory: String?
    ) async throws -> String
}
