import Foundation
import Domain

/// Retry policy for handling transient failures
public struct RetryPolicy: RetryPolicyProtocol, Sendable {
    let maxAttempts: Int
    let initialDelay: TimeInterval
    let maxDelay: TimeInterval
    let multiplier: Double

    public init(
        maxAttempts: Int = 3,
        initialDelay: TimeInterval = 0.1,
        maxDelay: TimeInterval = 5.0,
        multiplier: Double = 2.0
    ) {
        self.maxAttempts = maxAttempts
        self.initialDelay = initialDelay
        self.maxDelay = maxDelay
        self.multiplier = multiplier
    }

    /// Execute operation with exponential backoff retry
    public func execute<T: Sendable>(
        operation: @Sendable () async throws -> T
    ) async throws -> T {
        var lastError: Error?
        var currentDelay = initialDelay

        for attempt in 1...maxAttempts {
            do {
                return try await operation()
            } catch {
                lastError = error

                // Don't retry on final attempt
                guard attempt < maxAttempts else {
                    break
                }

                // Only retry on transient errors
                guard isRetriable(error) else {
                    throw error
                }

                // Wait before retrying with exponential backoff
                try? await Task.sleep(for: .seconds(currentDelay))

                // Increase delay for next attempt
                currentDelay = min(currentDelay * multiplier, maxDelay)
            }
        }

        throw lastError ?? RetryError.maxAttemptsExceeded
    }

    /// Determine if error is retriable
    private func isRetriable(_ error: Error) -> Bool {
        // Retry on process execution errors (could be transient)
        if let processError = error as? ProcessExecutorError {
            switch processError {
            case .commandFailed(_, let exitCode, _):
                // Retry on certain exit codes (e.g., temporary resource unavailable)
                return exitCode == 128 || exitCode == 129
            }
        }

        // Don't retry on domain-specific errors
        return false
    }
}

public enum RetryError: Error, LocalizedError {
    case maxAttemptsExceeded

    public var errorDescription: String? {
        switch self {
        case .maxAttemptsExceeded:
            "Maximum retry attempts exceeded"
        }
    }
}
