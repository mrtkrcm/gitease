import XCTest
@testable import Data
import Domain
import TestSupport

final class GitRepositoryTests: XCTestCase {
    var repository: GitRepository!
    var mockExecutor: MockProcessExecutor!
    var mockParser: MockDiffParser!

    override func setUp() {
        super.setUp()
        mockExecutor = MockProcessExecutor()
        mockParser = MockDiffParser()
        repository = GitRepository(processExecutor: mockExecutor, diffParser: mockParser)
    }

    func testOpenRepository_Success() async throws {
        // Setup mock responses
        // 1. rev-parse --git-dir
        // 2. branch --show-current
        // 3. rev-parse --verify main (detect base)
        // 4. status --porcelain (isClean)

        // Since execute returns the last result set or default empty string,
        // we might need to improve MockProcessExecutor to handle sequences or keyed responses if GitRepository logic depends heavily on specific outputs.
        // For now, MockProcessExecutor returns `executeResult` or empty string.
        // But `GitRepository` calls `execute` multiple times.
        // `getCurrentBranch` needs "main".
        // `detectBaseBranch` needs success.

        // Refactoring MockProcessExecutor to be smarter would be better, but for now let's set a generic success string
        mockExecutor.executeResult = .success("main")

        let info = try await repository.openRepository(at: "/repo")

        XCTAssertEqual(info.path, "/repo")
        XCTAssertEqual(info.currentBranch.name, "main")

        // Verify executor was called
        let commands = await mockExecutor.executedCommands
        XCTAssertTrue(commands.contains { $0.command == "git" && $0.arguments.contains("rev-parse") })
    }

    func testGetDiff() async throws {
        // Setup
        try await repository.openRepository(at: "/repo")
        mockParser.parseResult = .success([DiffFileBuilder().build()])

        // Execute
        let files = try await repository.getDiff(from: "main", to: "feature")

        // Verify
        XCTAssertEqual(files.count, 1)
        let commands = await mockExecutor.executedCommands
        XCTAssertTrue(commands.contains { $0.command == "git" && $0.arguments.contains("diff") })
    }
}
