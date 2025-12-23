import Foundation

/// Cache key for diff results
public struct CacheKey: Sendable, Hashable {
    public let repositoryPath: String
    public let fromBranch: String
    public let toBranch: String

    public init(repositoryPath: String, fromBranch: String, toBranch: String) {
        self.repositoryPath = repositoryPath
        self.fromBranch = fromBranch
        self.toBranch = toBranch
    }

    public var stringValue: String {
        "\(repositoryPath):\(fromBranch)...\(toBranch)"
    }
}
