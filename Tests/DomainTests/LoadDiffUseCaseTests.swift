import XCTest
@testable import Domain

final class LoadDiffUseCaseTests: XCTestCase {
    func testCalculatesStatistics() async throws {
        // Given
        let mockRepository = MockGitRepository()
        let useCase = LoadDiffUseCase(repository: mockRepository)

        // When
        let result = try await useCase.execute(repositoryPath: "/test/repo")

        // Then
        XCTAssertEqual(result.statistics.filesChanged, 2)
        XCTAssertEqual(result.statistics.linesAdded, 15)
        XCTAssertEqual(result.statistics.linesDeleted, 5)
        XCTAssertEqual(result.statistics.totalLinesChanged, 20)
    }

    func testReturnsRepositoryInfo() async throws {
        // Given
        let mockRepository = MockGitRepository()
        let useCase = LoadDiffUseCase(repository: mockRepository)

        // When
        let result = try await useCase.execute(repositoryPath: "/test/repo")

        // Then
        XCTAssertEqual(result.repositoryInfo.currentBranch.name, "feature")
        XCTAssertEqual(result.repositoryInfo.baseBranch.name, "main")
        XCTAssertEqual(result.repositoryInfo.path, "/test/repo")
    }

    func testHandlesEmptyDiff() async throws {
        // Given
        let mockRepository = MockGitRepositoryEmpty()
        let useCase = LoadDiffUseCase(repository: mockRepository)

        // When
        let result = try await useCase.execute(repositoryPath: "/test/repo")

        // Then
        XCTAssertTrue(result.files.isEmpty)
        XCTAssertEqual(result.statistics.filesChanged, 0)
        XCTAssertFalse(result.hasChanges)
    }
}

// MARK: - Mock Repository

actor MockGitRepository: GitRepositoryProtocol {
    func openRepository(at path: String) async throws -> RepositoryInfo {
        RepositoryInfo(
            path: path,
            currentBranch: BranchInfo(name: "feature", isRemote: false),
            baseBranch: BranchInfo(name: "main", isRemote: false),
            isClean: true
        )
    }

    func getCurrentBranch() async throws -> BranchInfo {
        BranchInfo(name: "feature", isRemote: false)
    }

    func detectBaseBranch() async throws -> BranchInfo {
        BranchInfo(name: "main", isRemote: false)
    }

    func isClean() async throws -> Bool {
        true
    }

    func getDiff(from: String, to: String) async throws -> [DiffFile] {
        [
            DiffFile(
                oldPath: "file1.swift",
                newPath: "file1.swift",
                status: .modified,
                hunks: [
                    DiffHunk(
                        oldStart: 1,
                        oldCount: 10,
                        newStart: 1,
                        newCount: 15,
                        header: "@@ -1,10 +1,15 @@",
                        lines: [
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 1),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 2),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 3),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 4),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 5),
                        ]
                    )
                ]
            ),
            DiffFile(
                oldPath: "file2.swift",
                newPath: "file2.swift",
                status: .modified,
                hunks: [
                    DiffHunk(
                        oldStart: 1,
                        oldCount: 10,
                        newStart: 1,
                        newCount: 15,
                        header: "@@ -1,10 +1,15 @@",
                        lines: [
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 1),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 2),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 3),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 4),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 5),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 6),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 7),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 8),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 9),
                            DiffLine(type: .addition, content: "new", oldLineNumber: nil, newLineNumber: 10),
                            DiffLine(type: .deletion, content: "old", oldLineNumber: 1, newLineNumber: nil),
                            DiffLine(type: .deletion, content: "old", oldLineNumber: 2, newLineNumber: nil),
                            DiffLine(type: .deletion, content: "old", oldLineNumber: 3, newLineNumber: nil),
                            DiffLine(type: .deletion, content: "old", oldLineNumber: 4, newLineNumber: nil),
                            DiffLine(type: .deletion, content: "old", oldLineNumber: 5, newLineNumber: nil),
                        ]
                    )
                ]
            )
        ]
    }

    func stageFile(at filePath: String) async throws {}
    func unstageFile(at filePath: String) async throws {}
    func getStagedFiles() async throws -> [String] { [] }
}

actor MockGitRepositoryEmpty: GitRepositoryProtocol {
    func openRepository(at path: String) async throws -> RepositoryInfo {
        RepositoryInfo(
            path: path,
            currentBranch: BranchInfo(name: "main", isRemote: false),
            baseBranch: BranchInfo(name: "main", isRemote: false),
            isClean: true
        )
    }

    func getCurrentBranch() async throws -> BranchInfo {
        BranchInfo(name: "main", isRemote: false)
    }

    func detectBaseBranch() async throws -> BranchInfo {
        BranchInfo(name: "main", isRemote: false)
    }

    func isClean() async throws -> Bool {
        true
    }

    func getDiff(from: String, to: String) async throws -> [DiffFile] {
        []
    }

    func stageFile(at filePath: String) async throws {}
    func unstageFile(at filePath: String) async throws {}
    func getStagedFiles() async throws -> [String] { [] }
}
