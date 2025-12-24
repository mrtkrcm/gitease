import Foundation
import Domain

public actor MockGitRepository: GitRepositoryProtocol {
    public var openRepositoryResult: Result<RepositoryInfo, Error>?
    public var currentBranchResult: Result<BranchInfo, Error>?
    public var baseBranchResult: Result<BranchInfo, Error>?
    public var isCleanResult: Result<Bool, Error>?
    public var getDiffResult: Result<[DiffFile], Error>?
    public var stageFileResult: Result<Void, Error>?
    public var unstageFileResult: Result<Void, Error>?
    public var getStagedFilesResult: Result<[String], Error>?

    public init() {}

    public func openRepository(at path: String) async throws -> RepositoryInfo {
        if let result = openRepositoryResult {
            return try result.get()
        }
        return RepositoryInfo(
            path: path,
            currentBranch: BranchInfo(name: "main", isRemote: false),
            baseBranch: BranchInfo(name: "main", isRemote: false),
            isClean: true
        )
    }

    public func getCurrentBranch() async throws -> BranchInfo {
        if let result = currentBranchResult {
            return try result.get()
        }
        return BranchInfo(name: "main", isRemote: false)
    }

    public func detectBaseBranch() async throws -> BranchInfo {
        if let result = baseBranchResult {
            return try result.get()
        }
        return BranchInfo(name: "main", isRemote: false)
    }

    public func isClean() async throws -> Bool {
        if let result = isCleanResult {
            return try result.get()
        }
        return true
    }

    public func getDiff(from: String, to: String) async throws -> [DiffFile] {
        if let result = getDiffResult {
            return try result.get()
        }
        return []
    }

    public func stageFile(at filePath: String) async throws {
        if let result = stageFileResult {
            try result.get()
        }
    }

    public func unstageFile(at filePath: String) async throws {
        if let result = unstageFileResult {
            try result.get()
        }
    }

    public func getStagedFiles() async throws -> [String] {
        if let result = getStagedFilesResult {
            return try result.get()
        }
        return []
    }
}
