import Foundation
import Domain

public struct MockOperationTimeout: OperationTimeoutProtocol {
    public init() {}
    public func execute<T: Sendable>(operation: @Sendable @escaping () async throws -> T) async throws -> T {
        try await operation()
    }
}
