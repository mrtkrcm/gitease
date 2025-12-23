/// Result of loading a diff between branches
public struct DiffResult: Sendable, Equatable {
    public let repositoryInfo: RepositoryInfo
    public let files: [DiffFile]
    public let statistics: DiffStatistics

    public init(
        repositoryInfo: RepositoryInfo,
        files: [DiffFile],
        statistics: DiffStatistics
    ) {
        self.repositoryInfo = repositoryInfo
        self.files = files
        self.statistics = statistics
    }

    /// Comparison description (e.g., "feature-branch vs main")
    public var comparisonDescription: String {
        "\(repositoryInfo.currentBranch.name) vs \(repositoryInfo.baseBranch.name)"
    }

    /// Whether there are any changes
    public var hasChanges: Bool {
        !files.isEmpty
    }
}
