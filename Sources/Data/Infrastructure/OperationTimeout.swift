import Foundation
import Domain

/// Timeout handler for long-running operations
public struct OperationTimeout: OperationTimeoutProtocol {
    private let duration: TimeInterval

    public init(duration: TimeInterval = 30.0) {
        self.duration = duration
    }

    /// Execute operation with timeout
    public func execute<T: Sendable>(
        operation: @Sendable @escaping () async throws -> T
    ) async throws -> T {
        try await withThrowingTaskGroup(of: T.self) { group in
            // Add the main operation
            group.addTask {
                try await operation()
            }

            // Add timeout task
            group.addTask {
                try await Task.sleep(for: .seconds(duration))
                throw TimeoutError.operationTimedOut(after: duration)
            }

            // Return first result (either success or timeout)
            guard let result = try await group.next() else {
                throw TimeoutError.operationFailed
            }

            // Cancel remaining task
            group.cancelAll()

            return result
        }
    }
}

public enum TimeoutError: Error, LocalizedError {
    case operationTimedOut(after: TimeInterval)
    case operationFailed

    public var errorDescription: String? {
        switch self {
        case .operationTimedOut(let duration):
            "Operation timed out after \(Int(duration)) seconds"
        case .operationFailed:
            "Operation failed"
        }
    }
}
