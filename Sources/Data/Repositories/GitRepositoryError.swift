import Foundation

/// Errors that can occur during git repository operations
public enum GitRepositoryError: Error, LocalizedError, Sendable {
    case notAGitRepository(path: String)
    case repositoryNotOpen
    case detachedHead
    case noBaseBranchFound

    public var errorDescription: String? {
        switch self {
        case .notAGitRepository(let path):
            "Not a git repository: \(path)"
        case .repositoryNotOpen:
            "Repository not opened. Call openRepository(at:) first."
        case .detachedHead:
            "Repository is in detached HEAD state"
        case .noBaseBranchFound:
            "Could not detect base branch (tried main, master, develop)"
        }
    }

    public var recoverySuggestion: String? {
        switch self {
        case .notAGitRepository:
            "Ensure the path points to a valid git repository directory."
        case .repositoryNotOpen:
            "Open a repository before performing operations."
        case .detachedHead:
            "Checkout a branch before using this tool."
        case .noBaseBranchFound:
            "Create a main, master, or develop branch."
        }
    }
}
