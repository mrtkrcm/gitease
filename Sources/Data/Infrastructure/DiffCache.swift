import Foundation
import Domain

/// Thread-safe cache for diff results to improve performance
public actor DiffCache: DiffCacheProtocol {
    private var cache: [String: CachedDiff] = [:]
    private let maxCacheSize: Int
    private let maxCacheAge: TimeInterval

    public init(maxCacheSize: Int = 10, maxCacheAge: TimeInterval = 300) {
        self.maxCacheSize = maxCacheSize
        self.maxCacheAge = maxCacheAge
    }

    /// Get cached diff result if available and not expired
    public func get(for key: CacheKey) -> DiffResult? {
        let cacheKey = key.stringValue

        guard let cached = cache[cacheKey] else {
            return nil
        }

        // Check if cache entry is expired
        if Date().timeIntervalSince(cached.timestamp) > maxCacheAge {
            cache.removeValue(forKey: cacheKey)
            return nil
        }

        return cached.result
    }

    /// Store diff result in cache
    public func set(_ result: DiffResult, for key: CacheKey) {
        let cacheKey = key.stringValue

        // Evict oldest entry if cache is full
        if cache.count >= maxCacheSize {
            evictOldest()
        }

        cache[cacheKey] = CachedDiff(result: result, timestamp: Date())
    }

    /// Clear all cached entries
    public func clear() {
        cache.removeAll()
    }

    /// Remove specific cache entry
    public func invalidate(for key: CacheKey) {
        cache.removeValue(forKey: key.stringValue)
    }

    private func evictOldest() {
        guard let oldestKey = cache.min(by: { $0.value.timestamp < $1.value.timestamp })?.key else {
            return
        }
        cache.removeValue(forKey: oldestKey)
    }
}

/// Cached diff entry with timestamp
private struct CachedDiff {
    let result: DiffResult
    let timestamp: Date
}
