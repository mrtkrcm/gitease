import Foundation
import Domain

/// Thread-safe actor for executing shell commands
public actor ProcessExecutor: ProcessExecutorProtocol {
    public init() {}

    public func execute(
        command: String,
        arguments: [String],
        workingDirectory: String? = nil
    ) async throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = [command] + arguments

        if let workingDirectory {
            process.currentDirectoryURL = URL(fileURLWithPath: workingDirectory)
        }

        let pipe = Pipe()
        let errorPipe = Pipe()
        process.standardOutput = pipe
        process.standardError = errorPipe

        try process.run()

        return try await withCheckedThrowingContinuation { continuation in
            process.terminationHandler = { proc in
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let errorData = errorPipe.fileHandleForReading.readDataToEndOfFile()

                if proc.terminationStatus == 0 {
                    let output = String(data: data, encoding: .utf8) ?? ""
                    continuation.resume(returning: output)
                } else {
                    let errorOutput = String(data: errorData, encoding: .utf8) ?? "Unknown error"
                    continuation.resume(throwing: ProcessExecutorError.commandFailed(
                        command: command,
                        exitCode: proc.terminationStatus,
                        message: errorOutput
                    ))
                }
            }
        }
    }
}

/// Errors that can occur during process execution
public enum ProcessExecutorError: Error, LocalizedError, Sendable {
    case commandFailed(command: String, exitCode: Int32, message: String)

    public var errorDescription: String? {
        switch self {
        case .commandFailed(let command, let exitCode, let message):
            "Command '\(command)' failed with exit code \(exitCode): \(message)"
        }
    }
}
