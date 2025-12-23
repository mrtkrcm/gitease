import Foundation
import Domain

/// Git repository implementation using actor for thread safety
public actor GitRepository: GitRepositoryProtocol {
    private let processExecutor: any ProcessExecutorProtocol
    private let diffParser: any DiffParserProtocol
    private var repositoryPath: String?

    public init(
        processExecutor: any ProcessExecutorProtocol,
        diffParser: any DiffParserProtocol
    ) {
        self.processExecutor = processExecutor
        self.diffParser = diffParser
    }

    public func openRepository(at path: String) async throws -> RepositoryInfo {
        // Validate git repository
        do {
            _ = try await processExecutor.execute(
                command: "git",
                arguments: ["rev-parse", "--git-dir"],
                workingDirectory: path
            )
        } catch {
            throw GitRepositoryError.notAGitRepository(path: path)
        }

        self.repositoryPath = path

        let currentBranch = try await getCurrentBranch()
        let baseBranch = try await detectBaseBranch()
        let isClean = try await isClean()

        return RepositoryInfo(
            path: path,
            currentBranch: currentBranch,
            baseBranch: baseBranch,
            isClean: isClean
        )
    }

    public func getCurrentBranch() async throws -> BranchInfo {
        guard let repositoryPath else {
            throw GitRepositoryError.repositoryNotOpen
        }

        let output = try await processExecutor.execute(
            command: "git",
            arguments: ["branch", "--show-current"],
            workingDirectory: repositoryPath
        )

        let branchName = output.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !branchName.isEmpty else {
            throw GitRepositoryError.detachedHead
        }

        return BranchInfo(name: branchName, isRemote: false)
    }

    public func detectBaseBranch() async throws -> BranchInfo {
        guard let repositoryPath else {
            throw GitRepositoryError.repositoryNotOpen
        }

        // Try main, master, develop in order
        for candidateName in ["main", "master", "develop"] {
            let output = try? await processExecutor.execute(
                command: "git",
                arguments: ["rev-parse", "--verify", candidateName],
                workingDirectory: repositoryPath
            )

            if output != nil {
                return BranchInfo(name: candidateName, isRemote: false)
            }
        }

        throw GitRepositoryError.noBaseBranchFound
    }

    public func isClean() async throws -> Bool {
        guard let repositoryPath else {
            throw GitRepositoryError.repositoryNotOpen
        }

        let output = try await processExecutor.execute(
            command: "git",
            arguments: ["status", "--porcelain"],
            workingDirectory: repositoryPath
        )

        return output.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public func getDiff(from: String, to: String) async throws -> [DiffFile] {
        guard let repositoryPath else {
            throw GitRepositoryError.repositoryNotOpen
        }

        let diffOutput = try await processExecutor.execute(
            command: "git",
            arguments: ["diff", "--unified=3", "\(from)...\(to)"],
            workingDirectory: repositoryPath
        )

        return try diffParser.parse(diffOutput)
    }

    public func stageFile(at filePath: String) async throws {
        guard let repositoryPath else {
            throw GitRepositoryError.repositoryNotOpen
        }

        _ = try await processExecutor.execute(
            command: "git",
            arguments: ["add", filePath],
            workingDirectory: repositoryPath
        )
    }

    public func unstageFile(at filePath: String) async throws {
        guard let repositoryPath else {
            throw GitRepositoryError.repositoryNotOpen
        }

        _ = try await processExecutor.execute(
            command: "git",
            arguments: ["restore", "--staged", filePath],
            workingDirectory: repositoryPath
        )
    }

    public func getStagedFiles() async throws -> [String] {
        guard let repositoryPath else {
            throw GitRepositoryError.repositoryNotOpen
        }

        let output = try await processExecutor.execute(
            command: "git",
            arguments: ["diff", "--name-only", "--cached"],
            workingDirectory: repositoryPath
        )

        let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return []
        }

        return trimmed.components(separatedBy: "\n")
    }
}
