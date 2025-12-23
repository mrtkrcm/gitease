/// Represents git repository metadata
public struct RepositoryInfo: Sendable, Equatable {
    public let path: String
    public let currentBranch: BranchInfo
    public let baseBranch: BranchInfo
    public let isClean: Bool

    public init(
        path: String,
        currentBranch: BranchInfo,
        baseBranch: BranchInfo,
        isClean: Bool
    ) {
        self.path = path
        self.currentBranch = currentBranch
        self.baseBranch = baseBranch
        self.isClean = isClean
    }
}
