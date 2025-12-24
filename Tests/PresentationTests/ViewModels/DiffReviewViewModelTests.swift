import XCTest
import Domain
import Data
import TestSupport
@testable import GitEaseApp

@MainActor
final class DiffReviewViewModelTests: XCTestCase {
    var viewModel: DiffReviewViewModel!
    var mockRepository: MockGitRepository!
    var mockCache: MockDiffCache!
    var mockRetry: MockRetryPolicy!
    var mockTimeout: MockOperationTimeout!

    override func setUp() {
        super.setUp()
        mockRepository = MockGitRepository()
        mockCache = MockDiffCache()
        mockRetry = MockRetryPolicy()
        mockTimeout = MockOperationTimeout()

        let loadDiffUseCase = LoadDiffUseCase(repository: mockRepository)
        let cachedLoadUseCase = LoadDiffWithCacheUseCase(
            baseUseCase: loadDiffUseCase,
            cache: mockCache,
            retryPolicy: mockRetry,
            timeout: mockTimeout
        )

        let transformUseCase = TransformToSideBySideUseCase()
        let stageUseCase = StageFileUseCase(repository: mockRepository)
        let unstageUseCase = UnstageFileUseCase(repository: mockRepository)

        viewModel = DiffReviewViewModel(
            loadDiffUseCase: cachedLoadUseCase,
            transformToSideBySideUseCase: transformUseCase,
            stageFileUseCase: stageUseCase,
            unstageFileUseCase: unstageUseCase
        )
    }

    func testLoadDiff_Success() async {
        // Given
        let file = DiffFileBuilder()
            .with(status: .modified)
            .build()

        mockRepository.getDiffResult = .success([file])
        mockRepository.openRepositoryResult = .success(RepositoryInfo(
            path: "/repo",
            currentBranch: BranchInfo(name: "feature", isRemote: false),
            baseBranch: BranchInfo(name: "main", isRemote: false),
            isClean: true
        ))

        // When
        await viewModel.loadDiff(repositoryPath: "/repo")

        // Then
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertEqual(viewModel.diffResult?.files.count, 1)
        XCTAssertEqual(viewModel.selectedFile?.displayPath, "new.swift")
        XCTAssertNil(viewModel.errorMessage)
    }

    func testFilterFiles() async {
        // Given
        let file1 = DiffFileBuilder().with(newPath: "FileA.swift").build()
        let file2 = DiffFileBuilder().with(newPath: "FileB.swift").build()

        mockRepository.getDiffResult = .success([file1, file2])
        await viewModel.loadDiff(repositoryPath: "/repo")

        // When
        viewModel.searchText = "FileA"

        // Then (wait for debounce if needed, but here filteredFiles is computed)
        // Note: filteredFiles relies on searchText which triggers debounce but if we access filteredFiles directly it uses current searchText?
        // Actually VM uses `debouncedSearch` to trigger updates. But `filteredFiles` property uses `searchText`.

        XCTAssertEqual(viewModel.filteredFiles.count, 1)
        XCTAssertEqual(viewModel.filteredFiles.first?.displayPath, "FileA.swift")
    }
}
