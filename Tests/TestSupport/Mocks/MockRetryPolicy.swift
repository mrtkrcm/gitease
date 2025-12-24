import Foundation
import Domain

public struct MockRetryPolicy: RetryPolicyProtocol {
    public init() {}
    public func execute<T: Sendable>(operation: @Sendable () async throws -> T) async throws -> T {
        try await operation()
    }
}
