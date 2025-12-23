import Foundation

/// Enhanced use case for loading diff with caching, retry, and timeout support
public struct LoadDiffWithCacheUseCase: Sendable {
    private let baseUseCase: LoadDiffUseCase
    private let cache: DiffCacheProtocol
    private let retryPolicy: RetryPolicyProtocol
    private let timeout: OperationTimeoutProtocol

    public init(
        baseUseCase: LoadDiffUseCase,
        cache: DiffCacheProtocol,
        retryPolicy: RetryPolicyProtocol,
        timeout: OperationTimeoutProtocol
    ) {
        self.baseUseCase = baseUseCase
        self.cache = cache
        self.retryPolicy = retryPolicy
        self.timeout = timeout
    }

    /// Execute with caching, retry, and timeout
    public func execute(
        repositoryPath: String,
        fromBranch: String? = nil,
        toBranch: String? = nil,
        bypassCache: Bool = false
    ) async throws -> DiffResult {
        // Create cache key
        let cacheKey = CacheKey(
            repositoryPath: repositoryPath,
            fromBranch: fromBranch ?? "",
            toBranch: toBranch ?? ""
        )

        // Check cache first
        if !bypassCache, let cached = await cache.get(for: cacheKey) {
            return cached
        }

        // Execute with timeout and retry
        let result = try await timeout.execute {
            try await retryPolicy.execute {
                try await baseUseCase.execute(repositoryPath: repositoryPath)
            }
        }

        // Cache successful result
        await cache.set(result, for: cacheKey)

        return result
    }

    /// Invalidate cache for specific repository
    public func invalidateCache(repositoryPath: String) async {
        let cacheKey = CacheKey(
            repositoryPath: repositoryPath,
            fromBranch: "",
            toBranch: ""
        )
        await cache.invalidate(for: cacheKey)
    }
}

/// Protocol for diff cache (enables testing)
public protocol DiffCacheProtocol: Sendable {
    func get(for key: CacheKey) async -> DiffResult?
    func set(_ result: DiffResult, for key: CacheKey) async
    func invalidate(for key: CacheKey) async
    func clear() async
}

/// Protocol for retry policy (enables testing)
public protocol RetryPolicyProtocol: Sendable {
    func execute<T: Sendable>(operation: @Sendable () async throws -> T) async throws -> T
}

/// Protocol for operation timeout (enables testing)
public protocol OperationTimeoutProtocol: Sendable {
    func execute<T: Sendable>(operation: @Sendable @escaping () async throws -> T) async throws -> T
}
