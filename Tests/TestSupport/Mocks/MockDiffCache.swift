import Foundation
import Domain

public actor MockDiffCache: DiffCacheProtocol {
    public var cache: [String: DiffResult] = [:]

    public init() {}

    public func get(for key: CacheKey) -> DiffResult? {
        return cache[key.stringValue]
    }

    public func set(_ result: DiffResult, for key: CacheKey) {
        cache[key.stringValue] = result
    }

    public func clear() {
        cache.removeAll()
    }

    public func invalidate(for key: CacheKey) {
        cache.removeValue(forKey: key.stringValue)
    }
}
