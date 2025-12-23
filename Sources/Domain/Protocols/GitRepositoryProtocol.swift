/// Protocol for git repository operations (implemented by Data layer)
public protocol GitRepositoryProtocol: Sendable {
    /// Open and validate a repository at the given path
    /// - Parameter path: Absolute path to the repository
    /// - Returns: Repository information including current and base branches
    /// - Throws: GitRepositoryError if not a valid repository
    func openRepository(at path: String) async throws -> RepositoryInfo

    /// Get the current branch
    /// - Returns: Current branch information
    /// - Throws: GitRepositoryError if repository not open or in detached HEAD
    func getCurrentBranch() async throws -> BranchInfo

    /// Detect the base branch (tries main → master → develop)
    /// - Returns: The detected base branch
    /// - Throws: GitRepositoryError if no base branch found
    func detectBaseBranch() async throws -> BranchInfo

    /// Check if repository is clean (no uncommitted changes)
    /// - Returns: True if working directory is clean
    /// - Throws: GitRepositoryError if repository not open
    func isClean() async throws -> Bool

    /// Get diff between two branches
    /// - Parameters:
    ///   - from: Source branch name
    ///   - to: Target branch name
    /// - Returns: Array of diff files
    /// - Throws: GitRepositoryError if operation fails
    func getDiff(from: String, to: String) async throws -> [DiffFile]

    /// Stage a file for commit
    /// - Parameter filePath: Path to the file to stage (relative to repository root)
    /// - Throws: GitRepositoryError if staging fails
    func stageFile(at filePath: String) async throws

    /// Unstage a file
    /// - Parameter filePath: Path to the file to unstage (relative to repository root)
    /// - Throws: GitRepositoryError if unstaging fails
    func unstageFile(at filePath: String) async throws

    /// Get list of staged files
    /// - Returns: Array of file paths that are staged
    /// - Throws: GitRepositoryError if operation fails
    func getStagedFiles() async throws -> [String]
}
