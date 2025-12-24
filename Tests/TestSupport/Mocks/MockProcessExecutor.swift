import Foundation
import Domain

public actor MockProcessExecutor: ProcessExecutorProtocol {
    public var executeResult: Result<String, Error>?
    public var executedCommands: [(command: String, arguments: [String], workingDirectory: String?)] = []

    public init() {}

    public func execute(
        command: String,
        arguments: [String],
        workingDirectory: String?
    ) async throws -> String {
        executedCommands.append((command, arguments, workingDirectory))
        if let result = executeResult {
            return try result.get()
        }
        return ""
    }
}
