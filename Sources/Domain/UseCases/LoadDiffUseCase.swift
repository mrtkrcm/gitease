import Foundation

/// Use case for loading diff between branches
public struct LoadDiffUseCase: Sendable {
    private let repository: any GitRepositoryProtocol

    public init(repository: any GitRepositoryProtocol) {
        self.repository = repository
    }

    /// Execute the use case to load diff for a repository
    /// - Parameter repositoryPath: Absolute path to the git repository
    /// - Returns: DiffResult containing repository info, files, and statistics
    /// - Throws: GitRepositoryError if repository operations fail
    public func execute(repositoryPath: String) async throws -> DiffResult {
        // Step 1: Open and validate repository
        let repoInfo = try await repository.openRepository(at: repositoryPath)

        // Step 2: Get diff between base and current branch
        let diffFiles = try await repository.getDiff(
            from: repoInfo.baseBranch.name,
            to: repoInfo.currentBranch.name
        )

        // Step 3: Calculate statistics
        let statistics = calculateStatistics(files: diffFiles)

        // Step 4: Return complete result
        return DiffResult(
            repositoryInfo: repoInfo,
            files: diffFiles,
            statistics: statistics
        )
    }

    /// Calculate statistics from diff files
    private func calculateStatistics(files: [DiffFile]) -> DiffStatistics {
        let totalAdded = files.reduce(0) { $0 + $1.linesAdded }
        let totalDeleted = files.reduce(0) { $0 + $1.linesDeleted }

        return DiffStatistics(
            filesChanged: files.count,
            linesAdded: totalAdded,
            linesDeleted: totalDeleted
        )
    }
}
